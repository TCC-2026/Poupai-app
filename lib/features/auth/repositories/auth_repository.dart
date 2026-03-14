import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

class AuthRepository {
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn.instance;

  // Obter usuário atual
  User? get currentUser => _firebaseAuth.currentUser;

  // Stream para monitorar estado da autenticação
  Stream<User?> get authStateChanges => _firebaseAuth.authStateChanges();

  // Login com Google
  Future<UserCredential> signInWithGoogle() async {
    try {
      // No google_sign_in v7.0.0+, o método signIn() foi renomeado para authenticate()
      final GoogleSignInAccount? googleUser = await _googleSignIn.authenticate();
      if (googleUser == null) {
        throw FirebaseAuthException(
          code: 'ERROR_ABORTED_BY_USER',
          message: 'Login cancelado pelo usuário.',
        );
      }

      // No v7.0.0+, googleUser.authentication não é mais um Future
      final googleAuth = googleUser.authentication;
      
      // No v7.0.0+, o accessToken deve ser solicitado explicitamente via authorizationClient
      // Escopos padrão para o Firebase funcionar corretamente
      final scopes = ['email', 'profile', 'openid'];
      
      // Tentamos obter a autorização silenciosamente primeiro
      GoogleSignInClientAuthorization? auth = await googleUser.authorizationClient.authorizationForScopes(scopes);
      
      // Se não tiver autorização (null), solicitamos ao usuário
      auth ??= await googleUser.authorizationClient.authorizeScopes(scopes);
      
      final String? accessToken = auth.accessToken;

      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: accessToken,
        idToken: googleAuth.idToken,
      );

      return await _firebaseAuth.signInWithCredential(credential);
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } catch (e) {
      throw 'Ocorreu um erro ao tentar fazer login com o Google.';
    }
  }

  // Login com Apple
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

  // Login genérico (atalho para e-mail e senha)
  Future<UserCredential> signIn(String email, String password) async {
    return await signInWithEmailAndPassword(email: email, password: password);
  }

  // Login com E-mail e Senha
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

  // Cadastro com E-mail e Senha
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

  // Logout
  Future<void> signOut() async {
    await _googleSignIn.signOut();
    await _firebaseAuth.signOut();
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
