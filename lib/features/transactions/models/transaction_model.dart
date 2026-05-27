enum TransactionType { income, expense }

class TransactionModel {
  final String id;
  final String title;
  final double value;
  final DateTime date;
  final String category;
  final String description;
  final TransactionType type;

  TransactionModel({
    required this.id,
    required this.title,
    required this.value,
    required this.date,
    required this.category,
    required this.type,
    this.description = '',
  });

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'value': value,
      'date': date.toIso8601String(),
      'category': category,
      'description': description,
      'type': type.name,
    };
  }

  factory TransactionModel.fromMap(Map<String, dynamic> map, String id) {
    return TransactionModel(
      id: id,
      // fallback para documentos antigos que ainda usam 'titulo'
      title: map['title'] as String? ?? map['titulo'] as String? ?? '',
      value: (map['value'] as num).toDouble(),
      date: DateTime.parse(map['date'] as String),
      category: map['category'] as String? ?? '',
      description: map['description'] ?? '',
      type: TransactionType.values.byName(map['type'] as String? ?? 'expense'),
    );
  }
}
