import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  final GoogleSignIn _googleSignIn = GoogleSignIn.instance;

  /// Registra um novo usuário com e-mail e senha e salva no banco de dados
  Future<UserCredential> registerWithEmailAndPassword({
    required String email,
    required String password,
    required String name,
    double initialBalance = 0.0,
    String? phone,
  }) async {
    // Verifica unicidade do telefone antes de criar qualquer registro
    if (phone != null && phone.isNotEmpty) {
      final existing = await _firestore
          .collection('users')
          .where('phone', isEqualTo: phone)
          .limit(1)
          .get();
      if (existing.docs.isNotEmpty) {
        throw 'Este número de telefone já está cadastrado em outra conta.';
      }
    }

    UserCredential? userCredential;
    try {
      userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      await userCredential.user?.updateDisplayName(name);

      await _firestore.collection('users').doc(userCredential.user!.uid).set({
        'name': name,
        'email': email,
        'phone': phone ?? '',
        'initialBalance': initialBalance,
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (initialBalance > 0) {
        await _firestore
            .collection('users')
            .doc(userCredential.user!.uid)
            .collection('transacoes')
            .add({
          'titulo': 'Saldo Inicial',
          'value': initialBalance,
          'date': DateTime.now().toIso8601String(),
          'category': 'Outros',
          'description': 'Saldo Inicial',
          'type': 'income',
        });
      }

      await userCredential.user?.reload();
      return userCredential;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } catch (e) {
      // Limpa Auth e o documento Firestore para permitir nova tentativa sem conflito
      if (_auth.currentUser != null) {
        final uid = _auth.currentUser!.uid;
        try {
          await _firestore.collection('users').doc(uid).delete();
        } catch (_) {}
        try {
          await _auth.currentUser!.delete();
        } catch (deleteError) {
          debugPrint('Erro ao limpar usuário após falha: $deleteError');
        }
      }
      rethrow;
    }
  }

  /// Realiza o login com o Google.
  /// Retorna [UserCredential] em caso de sucesso ou lança uma exceção amigável.
  Future<UserCredential> signInWithGoogle() async {
    try {
      // 1. Inicia o fluxo de autenticação interativo
      final googleUser = await _googleSignIn.authenticate();

      // 2. Obtém os detalhes de autenticação
      final GoogleSignInAuthentication googleAuth = googleUser.authentication;

      final idToken = googleAuth.idToken;
      if (idToken == null) {
        throw 'Não foi possível obter o token do Google. Tente novamente.';
      }

      // 3. Cria a credencial para o Firebase
      final AuthCredential credential = GoogleAuthProvider.credential(idToken: idToken);

      // 4. Faz o login no Firebase
      return await _auth.signInWithCredential(credential);
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } catch (e) {
      debugPrint('Erro no Google Sign-In (AuthService): $e');
      // Caso ocorra erro de plataforma ou rede
      if (e.toString().contains('network_error')) {
        throw 'Falha na conexão de rede ao tentar logar com o Google.';
      }
      if (e.toString().contains('Login cancelado')) {
        rethrow;
      }
      throw 'Ocorreu um erro ao tentar fazer login com o Google. Verifique sua conexão e tente novamente.';
    }
  }

  /// Desloga o usuário do Firebase e do Google
  Future<void> signOut() async {
    try {
      await _googleSignIn.signOut();
    } catch (_) {
      // Silencia erros se o Google já estiver deslogado
    }
    await _auth.signOut();
  }

  /// Converte erros do Firebase em mensagens amigáveis
  String _handleAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'account-exists-with-different-credential':
        return 'Já existe uma conta com este e-mail vinculada a outro método.';
      case 'invalid-credential':
        return 'Credenciais do Google expiradas ou inválidas.';
      case 'user-disabled':
        return 'Este usuário foi desativado.';
      case 'network-request-failed':
        return 'Verifique sua conexão com a internet.';
      default:
        return 'Erro na autenticação: ${e.message ?? 'Erro desconhecido'}';
    }
  }

  /// Finaliza o cadastro de um usuário que fez login social (Google/Apple)
  Future<void> finalizeSocialSignup({
    required String name,
    required String phone,
    double initialBalance = 0.0,
  }) async {
    final user = _auth.currentUser;
    if (user == null) throw 'Usuário não autenticado';

    try {
      // Verifica unicidade do telefone (exclui o próprio usuário da busca)
      if (phone.isNotEmpty) {
        final existing = await _firestore
            .collection('users')
            .where('phone', isEqualTo: phone)
            .limit(1)
            .get();
        final alreadyOwned = existing.docs.any((doc) => doc.id == user.uid);
        if (existing.docs.isNotEmpty && !alreadyOwned) {
          throw 'Este número de telefone já está cadastrado em outra conta.';
        }
      }

      // Atualiza o nome de exibição se necessário
      await user.updateDisplayName(name);

      // Salva os dados complementares no Cloud Firestore
      await _firestore.collection('users').doc(user.uid).set({
        'name': name,
        'email': user.email,
        'phone': phone,
        'initialBalance': initialBalance,
        'createdAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      // Se houver um saldo inicial, cria uma transação de receita correspondente
      if (initialBalance > 0) {
        // Verifica se já existe um saldo inicial para evitar duplicidade
        final snapshot = await _firestore
            .collection('users')
            .doc(user.uid)
            .collection('transacoes')
            .where('titulo', isEqualTo: 'Saldo Inicial')
            .get();

        if (snapshot.docs.isEmpty) {
          await _firestore
              .collection('users')
              .doc(user.uid)
              .collection('transacoes')
              .add({
            'titulo': 'Saldo Inicial',
            'value': initialBalance,
            'date': DateTime.now().toIso8601String(),
            'category': 'Outros',
            'description': 'Saldo Inicial',
            'type': 'income',
          });
        }
      }
    } catch (e) {
      throw 'Erro ao finalizar o cadastro social: $e';
    }
  }

  // Stream para ouvir mudanças no estado do usuário
  Stream<User?> get user => _auth.authStateChanges();
}
