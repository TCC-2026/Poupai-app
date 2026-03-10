# Auth Widgets
Componentes visuais que são usados apenas dentro das telas de autenticação.

### O que vai aqui?
- `AuthTextField`, `SocialLoginButton`, `AuthLogo`.

### Exemplo de arquivo (`auth_text_field.dart`):
```dart
class AuthTextField extends StatelessWidget {
  final String label;
  AuthTextField({required this.label});

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      decoration: InputDecoration(labelText: label),
    );
  }
}
```
