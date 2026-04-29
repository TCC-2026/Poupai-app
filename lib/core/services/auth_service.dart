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
    String? phone,
  }) async {
    try {
      UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      
      // Atualiza o nome de exibição do usuário no Auth
      await userCredential.user?.updateDisplayName(name);
      
      // Salva os dados do usuário no Cloud Firestore
      await _firestore.collection('users').doc(userCredential.user!.uid).set({
        'name': name,
        'email': email,
        'phone': phone ?? '',
        'createdAt': FieldValue.serverTimestamp(),
      });

      await userCredential.user?.reload();
      
      return userCredential;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } catch (e) {
      throw 'Ocorreu um erro ao tentar criar a conta.';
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
      
      // 3. Cria a credencial para o Firebase
      final AuthCredential credential = GoogleAuthProvider.credential(
        idToken: googleAuth.idToken,
      );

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

  // Stream para ouvir mudanças no estado do usuário
  Stream<User?> get user => _auth.authStateChanges();
}
