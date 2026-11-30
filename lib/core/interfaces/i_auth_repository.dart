import 'package:firebase_auth/firebase_auth.dart';

abstract class IAuthRepository {
  User? get currentUser;
  Stream<User?> get authStateChanges;

  Future<UserCredential> signInWithEmailAndPassword({
    required String email,
    required String password,
  });

  Future<UserCredential> signUpWithEmailAndPassword({
    required String email,
    required String password,
  });

  Future<UserCredential> signInWithGoogle();
  Future<UserCredential> signInWithApple();
  Future<void> signOut();
  Future<void> sendPasswordResetEmail(String email);

  /// Reautentica o usuário atual com a senha (contas email/senha).
  /// Necessário antes de [deleteAccount] quando o login não é recente.
  Future<void> reauthenticateWithPassword(String password);

  /// Reautentica o usuário atual via Google (contas Google).
  Future<void> reauthenticateWithGoogle();

  /// Troca o nome exibido: atualiza o `displayName` no Firebase Auth e o
  /// campo `name` em `/users/{uid}`.
  Future<void> updateDisplayName(String name);

  /// Troca a senha (contas email/senha): reautentica com [currentPassword]
  /// e grava [newPassword]. Erros já vêm como mensagem em português.
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  });

  /// Exclui definitivamente a conta: apaga `/users/{uid}/transacoes`,
  /// `/users/{uid}/limites`, o documento `/users/{uid}` e o usuário no
  /// Firebase Auth. Requer reautenticação recente (ver métodos acima).
  Future<void> deleteAccount();
}
