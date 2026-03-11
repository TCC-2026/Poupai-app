# Auth Models
Define como os dados do usuário são estruturados no código.

### O que vai aqui?
- Classes de dados com métodos para converter de/para JSON (útil para Firebase/APIs).

### Exemplo de arquivo (`user_model.dart`):
```dart
class UserModel {
  final String id;
  final String email;
  final String name;

  UserModel({required this.id, required this.email, required this.name});

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'],
      email: map['email'],
      name: map['name'],
    );
  }
}
```
