# Auth Repositories
Onde você coloca o código que realmente fala com o "mundo externo" (Firebase, APIs, etc).

### O que vai aqui?
- Chamadas ao `FirebaseAuth.instance` ou `FirebaseFirestore`.

### Exemplo de arquivo (`auth_repository.dart`):
```dart
class AuthRepository {
  Future<void> signIn(String email, String password) async {
    // Aqui você usaria o pacote do Firebase:
    // await FirebaseAuth.instance.signInWithEmailAndPassword(...);
  }
}
```
