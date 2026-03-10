# Auth Pages
Contém as telas completas da funcionalidade.

### O que vai aqui?
- `LoginPage`, `RegisterPage`, `ForgotPasswordPage`.

### Exemplo de arquivo (`login_page.dart`):
```dart
class LoginPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      app_body: Column(
        children: [
          AuthTextField(label: 'E-mail'),
          ElevatedButton(onPressed: () => controller.login(), child: Text('Entrar')),
        ],
      ),
    );
  }
}
```
