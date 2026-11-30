import 'package:excel/excel.dart';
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
      expect(
        buildTransactionsCsv([_tx(description: 'a;b')]),
        contains(';"a;b"\r\n'),
      );
      expect(
        buildTransactionsCsv([_tx(title: 'Diz "oi"')]),
        contains(';"Diz ""oi""";'),
      );
      expect(
        buildTransactionsCsv([_tx(description: 'linha1\nlinha2')]),
        contains(';"linha1\nlinha2"\r\n'),
      );
    });

    test('texto que começa com = + - @ não vira fórmula', () {
      expect(
        buildTransactionsCsv([_tx(title: '=SOMA(A1)')]),
        contains(";'=SOMA(A1);"),
      );
      expect(
        buildTransactionsCsv([_tx(title: '-5 reais')]),
        contains(";'-5 reais;"),
      );
      expect(buildTransactionsCsv([_tx(title: '+1')]), contains(";'+1;"));
      expect(buildTransactionsCsv([_tx(title: '@x')]), contains(";'@x;"));
    });
  });

  test('encodeCsvUtf8WithBom prefixa o BOM do UTF-8', () {
    expect(encodeCsvUtf8WithBom('ç'), [0xEF, 0xBB, 0xBF, 0xC3, 0xA7]);
  });

  group('buildTransactionsXlsx', () {
    Sheet decode(List<TransactionModel> txs) {
      final excel = Excel.decodeBytes(buildTransactionsXlsx(txs));
      expect(excel.tables.keys, ['Extrato']);
      return excel['Extrato'];
    }

    test('cabeçalho igual ao do CSV', () {
      final sheet = decode([]);
      expect(
        sheet.rows.first.map((c) => c?.value.toString()).toList(),
        header.split(';'),
      );
      expect(sheet.maxRows, 1);
    });

    test('data como data e valor como número', () {
      final row = decode([_tx()]).rows[1];
      expect(row[0]?.value, const DateCellValue(year: 2026, month: 5, day: 21));
      expect(row[1]?.value, TextCellValue('Mercado'));
      expect(row[2]?.value, TextCellValue('Despesa'));
      expect(row[3]?.value, TextCellValue('Alimentação'));
      expect(_number(row[4]?.value), 180.0);
      expect(row[5]?.value, TextCellValue(''));
    });

    test('ordem crescente e texto sem prefixo de fórmula', () {
      final rows = decode([
        _tx(id: 'b', title: '=SOMA(A1)', date: DateTime(2026, 6, 10)),
        _tx(
          id: 'a',
          title: 'Antes',
          date: DateTime(2026, 6, 1),
          type: TransactionType.income,
          value: 1234.5,
        ),
      ]).rows;
      expect(rows[1][1]?.value, TextCellValue('Antes'));
      expect(rows[1][2]?.value, TextCellValue('Receita'));
      expect(_number(rows[1][4]?.value), 1234.5);
      // XLSX grava texto como texto: não precisa do prefixo ' do CSV.
      expect(rows[2][1]?.value, TextCellValue('=SOMA(A1)'));
    });
  });
}

/// Valor numérico da célula. Ao reler o arquivo, o pacote devolve 180.0 como
/// IntCellValue (o XML guarda "180"); o que importa é a célula ser número.
num? _number(CellValue? value) => switch (value) {
  IntCellValue(:final value) => value,
  DoubleCellValue(:final value) => value,
  _ => null,
};
