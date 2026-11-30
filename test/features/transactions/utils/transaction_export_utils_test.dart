import 'package:flutter_test/flutter_test.dart';
import 'package:poupai/features/transactions/models/transaction_model.dart';
import 'package:poupai/features/transactions/utils/transaction_export_utils.dart';

TransactionModel _tx({
  String id = '1',
  String title = 'Mercado',
  double value = 180.0,
  DateTime? date,
  String category = 'Alimentação',
  String description = '',
  TransactionType type = TransactionType.expense,
}) {
  return TransactionModel(
    id: id,
    title: title,
    value: value,
    date: date ?? DateTime(2026, 5, 21),
    category: category,
    description: description,
    type: type,
  );
}

List<String> _lines(String csv) => csv.split('\r\n');

void main() {
  const header = 'Data;Título;Tipo;Categoria;Valor;Descrição';

  group('buildTransactionsCsv', () {
    test('lista vazia gera só o cabeçalho', () {
      expect(buildTransactionsCsv([]), '$header\r\n');
    });

    test('despesa simples', () {
      final csv = buildTransactionsCsv([_tx()]);
      expect(_lines(csv)[1], '21/05/2026;Mercado;Despesa;Alimentação;180,00;');
      expect(csv.endsWith('\r\n'), isTrue);
    });

    test('receita e arredondamento do valor', () {
      final receita = buildTransactionsCsv([
        _tx(value: 1234.5, type: TransactionType.income, category: 'Salário'),
      ]);
      expect(receita, contains(';Receita;'));
      expect(receita, contains('1234,50'));

      final arredondado = buildTransactionsCsv([_tx(value: 0.1 + 0.2)]);
      expect(_lines(arredondado)[1], contains(';0,30;'));
    });

    test('ordena por data crescente', () {
      final csv = buildTransactionsCsv([
        _tx(id: 'b', title: 'Depois', date: DateTime(2026, 6, 10)),
        _tx(id: 'a', title: 'Antes', date: DateTime(2026, 6, 1)),
      ]);
      final lines = _lines(csv);
      expect(lines[1], contains('Antes'));
      expect(lines[2], contains('Depois'));
    });

    test('campos com ; aspas ou quebra de linha vão entre aspas', () {
      expect(buildTransactionsCsv([_tx(description: 'a;b')]),
          contains(';"a;b"\r\n'));
      expect(buildTransactionsCsv([_tx(title: 'Diz "oi"')]),
          contains(';"Diz ""oi""";'));
      expect(buildTransactionsCsv([_tx(description: 'linha1\nlinha2')]),
          contains(';"linha1\nlinha2"\r\n'));
    });

    test('texto que começa com = + - @ não vira fórmula', () {
      expect(buildTransactionsCsv([_tx(title: '=SOMA(A1)')]),
          contains(";'=SOMA(A1);"));
      expect(buildTransactionsCsv([_tx(title: '-5 reais')]),
          contains(";'-5 reais;"));
      expect(buildTransactionsCsv([_tx(title: '+1')]), contains(";'+1;"));
      expect(buildTransactionsCsv([_tx(title: '@x')]), contains(";'@x;"));
    });
  });

  test('encodeCsvUtf8WithBom prefixa o BOM do UTF-8', () {
    expect(encodeCsvUtf8WithBom('ç'), [0xEF, 0xBB, 0xBF, 0xC3, 0xA7]);
  });
}
