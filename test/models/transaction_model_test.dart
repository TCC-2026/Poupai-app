import 'package:flutter_test/flutter_test.dart';
import 'package:poupai/features/transactions/models/transaction_model.dart';

void main() {
  final baseDate = DateTime(2026, 5, 1, 10, 30);
  final baseDateIso = baseDate.toIso8601String();

  Map<String, dynamic> validMap({
    String title = 'Mercado',
    double value = 150.0,
    String? date,
    String category = 'Alimentação',
    String description = 'Compras da semana',
    String type = 'expense',
  }) =>
      {
        'title': title,
        'value': value,
        'date': date ?? baseDateIso,
        'category': category,
        'description': description,
        'type': type,
      };

  group('TransactionModel.fromMap', () {
    test('cria modelo corretamente com todos os campos presentes', () {
      final model = TransactionModel.fromMap(validMap(), 'id-1');

      expect(model.id, equals('id-1'));
      expect(model.title, equals('Mercado'));
      expect(model.value, equals(150.0));
      expect(model.date, equals(baseDate));
      expect(model.category, equals('Alimentação'));
      expect(model.description, equals('Compras da semana'));
      expect(model.type, equals(TransactionType.expense));
    });

    test('title nulo usa fallback vazio', () {
      final map = validMap()..remove('title');
      final model = TransactionModel.fromMap(map, 'id-2');
      expect(model.title, equals(''));
    });

    test('title null no map usa fallback vazio', () {
      final map = validMap();
      map['title'] = null;
      final model = TransactionModel.fromMap(map, 'id-3');
      expect(model.title, equals(''));
    });

    test('fallback lê campo legado "titulo" de documentos antigos', () {
      final map = {'titulo': 'Legado', 'value': 10.0, 'date': baseDateIso, 'category': 'Outros', 'description': '', 'type': 'expense'};
      final model = TransactionModel.fromMap(map, 'id-legacy');
      expect(model.title, equals('Legado'));
    });

    test('category nulo usa fallback vazio', () {
      final map = validMap()..remove('category');
      final model = TransactionModel.fromMap(map, 'id-4');
      expect(model.category, equals(''));
    });

    test('description ausente usa fallback vazio', () {
      final map = validMap()..remove('description');
      final model = TransactionModel.fromMap(map, 'id-5');
      expect(model.description, equals(''));
    });

    test('type "income" mapeado para TransactionType.income', () {
      final model = TransactionModel.fromMap(validMap(type: 'income'), 'id-6');
      expect(model.type, equals(TransactionType.income));
    });

    test('type "expense" mapeado para TransactionType.expense', () {
      final model = TransactionModel.fromMap(validMap(type: 'expense'), 'id-7');
      expect(model.type, equals(TransactionType.expense));
    });

    test('type nulo usa fallback "expense"', () {
      final map = validMap();
      map['type'] = null;
      final model = TransactionModel.fromMap(map, 'id-8');
      expect(model.type, equals(TransactionType.expense));
    });

    test('type inválido lança ArgumentError', () {
      final map = validMap(type: 'invalido');
      expect(() => TransactionModel.fromMap(map, 'id-9'), throwsArgumentError);
    });

    test('value inteiro é convertido para double', () {
      final map = validMap()..['value'] = 200;
      final model = TransactionModel.fromMap(map, 'id-10');
      expect(model.value, isA<double>());
      expect(model.value, equals(200.0));
    });

    test('date ISO 8601 é parseada corretamente', () {
      final model = TransactionModel.fromMap(validMap(), 'id-11');
      expect(model.date.year, equals(2026));
      expect(model.date.month, equals(5));
      expect(model.date.day, equals(1));
    });
  });

  group('TransactionModel.toMap', () {
    TransactionModel buildModel({
      String title = 'Salário',
      double value = 5000.0,
      String category = 'Salário',
      String description = '',
      TransactionType type = TransactionType.income,
    }) =>
        TransactionModel(
          id: 'id-local',
          title: title,
          value: value,
          date: baseDate,
          category: category,
          description: description,
          type: type,
        );

    test('serializa todos os campos obrigatórios', () {
      final map = buildModel().toMap();

      expect(map.containsKey('title'), isTrue);
      expect(map.containsKey('value'), isTrue);
      expect(map.containsKey('date'), isTrue);
      expect(map.containsKey('category'), isTrue);
      expect(map.containsKey('description'), isTrue);
      expect(map.containsKey('type'), isTrue);
    });

    test('id não é incluído no toMap (gerenciado pelo Firestore)', () {
      final map = buildModel().toMap();
      expect(map.containsKey('id'), isFalse);
    });

    test('title é serializado corretamente', () {
      final map = buildModel(title: 'Freelance').toMap();
      expect(map['title'], equals('Freelance'));
    });

    test('type income é serializado como "income"', () {
      final map = buildModel(type: TransactionType.income).toMap();
      expect(map['type'], equals('income'));
    });

    test('type expense é serializado como "expense"', () {
      final map = buildModel(type: TransactionType.expense).toMap();
      expect(map['type'], equals('expense'));
    });

    test('date é serializada em formato ISO 8601', () {
      final map = buildModel().toMap();
      expect(map['date'], equals(baseDateIso));
    });

    test('description vazia é serializada como string vazia', () {
      final map = buildModel(description: '').toMap();
      expect(map['description'], equals(''));
    });
  });

  group('Roundtrip fromMap → toMap', () {
    test('dados preservados após serialização e desserialização', () {
      final original = TransactionModel(
        id: 'rtrip-1',
        title: 'Conta de luz',
        value: 87.50,
        date: baseDate,
        category: 'Moradia',
        description: 'Fatura de maio',
        type: TransactionType.expense,
      );

      final map = original.toMap();
      final restored = TransactionModel.fromMap(map, 'rtrip-1');

      expect(restored.title, equals(original.title));
      expect(restored.value, equals(original.value));
      expect(restored.date, equals(original.date));
      expect(restored.category, equals(original.category));
      expect(restored.description, equals(original.description));
      expect(restored.type, equals(original.type));
    });
  });

  group('Construtor', () {
    test('description tem valor padrão vazio quando omitida', () {
      final model = TransactionModel(
        id: 'c-1',
        title: 'Teste',
        value: 10.0,
        date: baseDate,
        category: 'Outros',
        type: TransactionType.expense,
      );
      expect(model.description, equals(''));
    });
  });
}
