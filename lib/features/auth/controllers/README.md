# Auth Controllers
Aqui fica a lógica que conecta a tela (UI) aos dados (Repository). É onde você gerencia o estado da tela (ex: carregando, erro, sucesso).

### O que vai aqui?
- Classes que estendem `ChangeNotifier`, `Cubit` ou `Bloc`.

### Exemplo de arquivo (`auth_controller.dart`):
```dart
class AuthController extends ChangeNotifier {
  final AuthRepository _repository;
  bool isLoading = false;

  AuthController(this._repository);

  Future<void> login(String email, String password) async {
    isLoading = true;
    notifyListeners();
    
    await _repository.signIn(email, password);
    
    isLoading = false;
    notifyListeners();
  }
}
```
