# Camada App

Configurações globais e inicialização do Flutter.

### O que vai aqui?
- **app.dart**: O widget `MaterialApp` ou `CupertinoApp`.
- **app_routes.dart**: Definição das rotas e navegação.
- **app_theme.dart**: Definição de temas Light/Dark.

### Exemplo de arquivo:
`lib/app/app.dart`
```dart
import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';

class PoupaIApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Poupaí',
      theme: ThemeData(primarySwatch: Colors.green),
      home: Container(), // Home inicial
    );
  }
}
```
