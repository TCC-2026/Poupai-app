# Camada Core

Esta camada contém código compartilhado que é independente de regras de negócio específicas.

### O que vai aqui?
- **constants/**: Cores, chaves de API, strings globais.
- **exceptions/**: Classes de erro customizadas.
- **services/**: Clientes de API, Wrappers de Firebase/Gemini.
- **utils/**: Formatadores de moeda, validadores de e-mail.
- **widgets/**: Componentes UI que são usados em TODO o app (ex: Botão Padrão).

### Exemplo de arquivo:
`lib/core/constants/app_colors.dart`
```dart
import 'package:flutter/material.dart';

class AppColors {
  static const Color primary = Color(0xFF4CAF50); // Verde Poupaí
  static const Color background = Color(0xFFF5F5F5);
}
```
