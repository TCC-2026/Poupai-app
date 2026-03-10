# Camada Shared

Modelos e recursos que são compartilhados entre múltiplas features, mas que possuem significado de negócio.

### O que vai aqui?
- **models/**: Modelos de dados comuns (ex: TransactionModel, GoalModel).
- **repositories/**: Repositórios que gerenciam dados globais.

### Exemplo de arquivo:
`lib/shared/models/transaction_model.dart`
```dart
class TransactionModel {
  final String id;
  final double value;
  final DateTime date;
  final String category;

  TransactionModel({required this.id, required this.value, required this.date, required this.category});
}
```
