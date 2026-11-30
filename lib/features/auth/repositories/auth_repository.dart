import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'package:flutter/foundation.dart';
import '../../../core/interfaces/i_auth_repository.dart';

class AuthRepository implements IAuthRepository {
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final GoogleSignIn _googleSignIn = GoogleSignIn.instance;

  @override
  User? get currentUser => _firebaseAuth.currentUser;

  @override
  Stream<User?> get authStateChanges => _firebaseAuth.authStateChanges();

  @override
  Future<UserCredential> signInWithGoogle() async {
    try {
      if (kIsWeb) {
        return await _firebaseAuth.signInWithPopup(GoogleAuthProvider());
      }

      final googleUser = await _googleSignIn.authenticate();
      final GoogleSignInAuthentication googleAuth = googleUser.authentication;

      final idToken = googleAuth.idToken;
      if (idToken == null) {
        throw 'Não foi possível obter o token do Google. Tente novamente.';
      }

      final AuthCredential credential = GoogleAuthProvider.credential(idToken: idToken);
      return await _firebaseAuth.signInWithCredential(credential);
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } catch (e) {
      debugPrint('Erro no Google Sign-In: $e');
      if (e.toString().contains('network_error')) {
        throw 'Falha na conexão de rede ao tentar logar com o Google.';
      }
      if (e.toString().contains('Login cancelado')) {
        rethrow;
      }
      throw 'Ocorreu um erro ao tentar fazer login com o Google. Verifique sua conexão e se o Google Play Services está atualizado.';
    }
  }

  @override
  Future<UserCredential> signInWithApple() async {
    try {
      final appleCredential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
      );

      final OAuthCredential credential = OAuthProvider('apple.com').credential(
        idToken: appleCredential.identityToken,
        accessToken: appleCredential.authorizationCode,
      );

      return await _firebaseAuth.signInWithCredential(credential);
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } catch (e) {
      throw 'Ocorreu um erro ao tentar fazer login com a Apple.';
    }
  }

  @override
  Future<UserCredential> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      return await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  @override
  Future<UserCredential> signUpWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      return await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  @override
  Future<void> signOut() async {
    // Só contas Google têm credencial do Google para limpar. Ler antes do
    // signOut do Firebase, que zera o currentUser.
    final usedGoogle = _firebaseAuth.currentUser?.providerData
            .any((p) => p.providerId == 'google.com') ??
        false;

    try {
      await _firebaseAuth.signOut();
    } catch (_) {}

    // GoogleSignIn.signOut() em web requer o script GIS no index.html.
    // Sem ele, a chamada pode bloquear — ignoramos no web.
    // No Android ele chama o Credential Manager (clearCredentialState), que
    // passa pelo Google Play Services e leva alguns segundos: roda em segundo
    // plano para não segurar a saída do app. A sessão do app já acabou no
    // signOut do Firebase acima.
    if (!kIsWeb && usedGoogle) {
      unawaited(_googleSignIn.signOut().then((_) {}, onError: (_) {}));
    }
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _firebaseAuth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  @override
  Future<void> updateDisplayName(String name) async {
    final user = _firebaseAuth.currentUser;
    if (user == null) throw 'Usuário não autenticado.';
    final trimmed = name.trim();
    if (trimmed.isEmpty) throw 'Informe um nome.';

    await user.updateDisplayName(trimmed);
    await _firestore
        .collection('users')
        .doc(user.uid)
        .set({'name': trimmed}, SetOptions(merge: true));
    await user.reload();
  }

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final user = _firebaseAuth.currentUser;
    final email = user?.email;
    if (user == null || email == null) throw 'Usuário não autenticado.';

    try {
      final credential =
          EmailAuthProvider.credential(email: email, password: currentPassword);
      await user.reauthenticateWithCredential(credential);
    } on FirebaseAuthException catch (e) {
      if (e.code == 'wrong-password' || e.code == 'invalid-credential') {
        throw 'Senha atual incorreta.';
      }
      throw _handleAuthException(e);
    }

    try {
      await user.updatePassword(newPassword);
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  @override
  Future<void> reauthenticateWithPassword(String password) async {
    final user = _firebaseAuth.currentUser;
    final email = user?.email;
    if (user == null || email == null) {
      throw 'Não foi possível reautenticar: usuário sem e-mail associado.';
    }
    try {
      final credential = EmailAuthProvider.credential(email: email, password: password);
      await user.reauthenticateWithCredential(credential);
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  @override
  Future<void> reauthenticateWithGoogle() async {
    final user = _firebaseAuth.currentUser;
    if (user == null) throw 'Usuário não autenticado.';
    try {
      if (kIsWeb) {
        await user.reauthenticateWithPopup(GoogleAuthProvider());
        return;
      }

      final googleUser = await _googleSignIn.authenticate();
      final GoogleSignInAuthentication googleAuth = googleUser.authentication;
      final idToken = googleAuth.idToken;
      if (idToken == null) {
        throw 'Não foi possível obter o token do Google. Tente novamente.';
      }

      final credential = GoogleAuthProvider.credential(idToken: idToken);
      await user.reauthenticateWithCredential(credential);
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } catch (e) {
      debugPrint('Erro ao reautenticar com Google: $e');
      throw 'Ocorreu um erro ao reautenticar com o Google. Tente novamente.';
    }
  }

  @override
  Future<void> deleteAccount() async {
    final user = _firebaseAuth.currentUser;
    if (user == null) throw 'Usuário não autenticado.';
    final uid = user.uid;

    try {
      await _deleteAllDocsInCollection(_firestore.collection('users').doc(uid).collection('transacoes'));
      await _deleteAllDocsInCollection(_firestore.collection('users').doc(uid).collection('limites'));
      await _firestore.collection('users').doc(uid).delete();
      await user.delete();
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  Future<void> _deleteAllDocsInCollection(CollectionReference collection) async {
    const batchSize = 500;
    while (true) {
      final snapshot = await collection.limit(batchSize).get();
      if (snapshot.docs.isEmpty) break;

      final batch = _firestore.batch();
      for (final doc in snapshot.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();

      if (snapshot.docs.length < batchSize) break;
    }
  }

  // Tratamento de erros amigável
  String _handleAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'Nenhum usuário encontrado para este e-mail.';
      case 'wrong-password':
        return 'Senha incorreta. Tente novamente.';
      case 'invalid-email':
        return 'O e-mail informado não é válido.';
      case 'user-disabled':
        return 'Este usuário foi desativado.';
      case 'email-already-in-use':
        return 'Este e-mail já está sendo utilizado por outra conta.';
      case 'weak-password':
        return 'A senha fornecida é muito fraca.';
      case 'invalid-credential':
        return 'Credenciais inválidas. Verifique seu e-mail e senha.';
      case 'ERROR_ABORTED_BY_USER':
        return 'Login cancelado pelo usuário.';
      default:
        return e.message ?? 'Ocorreu um erro inesperado na autenticação.';
    }
  }
}
