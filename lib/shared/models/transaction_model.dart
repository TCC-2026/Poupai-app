/// Modelo compartilhado de transação
class TransactionModel {
  final String id;
  final double value;
  final DateTime date;
  final String category;
  final String description;

  TransactionModel({
    required this.id,
    required this.value,
    required this.date,
    required this.category,
    this.description = '',
  });
}
