import 'dart:convert';
import 'dart:typed_data';

import 'package:excel/excel.dart';
import 'package:intl/intl.dart';

import '../models/transaction_model.dart';

/// Funções puras de exportação do extrato (RF012).
///
/// O CSV segue o padrão do Excel em pt-BR: separador `;`, vírgula decimal,
/// quebra de linha `\r\n` e BOM UTF-8 (sem ele o Excel quebra os acentos).

const _csvHeader = [
  'Data',
  'Título',
  'Tipo',
  'Categoria',
  'Valor',
  'Descrição',
];

final _dateFormat = DateFormat('dd/MM/yyyy');

/// Gera o CSV do extrato, com as transações em ordem de data crescente.
String buildTransactionsCsv(List<TransactionModel> transactions) {
  final sorted = [...transactions]..sort((a, b) => a.date.compareTo(b.date));

  final buffer = StringBuffer()..write('${_csvHeader.join(';')}\r\n');
  for (final tx in sorted) {
    final row = [
      _dateFormat.format(tx.date),
      _textField(tx.title),
      tx.type == TransactionType.income ? 'Receita' : 'Despesa',
      _textField(tx.category),
      tx.value.toStringAsFixed(2).replaceAll('.', ','),
      _textField(tx.description),
    ];
    buffer.write('${row.join(';')}\r\n');
  }
  return buffer.toString();
}

/// Bytes do CSV em UTF-8 com BOM (`EF BB BF`).
Uint8List encodeCsvUtf8WithBom(String csv) {
  return Uint8List.fromList([0xEF, 0xBB, 0xBF, ...utf8.encode(csv)]);
}

/// Campo de texto livre (pode vir do agente do WhatsApp):
/// 1. prefixa `'` se começar com caractere que o Excel interpreta como fórmula;
/// 2. coloca entre aspas se tiver `;`, aspas ou quebra de linha.
String _textField(String value) {
  var field = value;
  if (field.isNotEmpty && '=+-@\t\r'.contains(field[0])) {
    field = "'$field";
  }
  if (field.contains(RegExp('[;"\r\n]'))) {
    field = '"${field.replaceAll('"', '""')}"';
  }
  return field;
}

const _xlsxSheetName = 'Extrato';

/// Gera o extrato em XLSX (aba "Extrato"), com as mesmas colunas e a mesma
/// ordem do CSV. Data é célula de data (`dd/mm/yyyy`) e valor é número
/// (`#,##0.00`), então dá para ordenar, filtrar e somar direto no Excel.
/// Texto é gravado como texto: não precisa do prefixo `'` do CSV.
List<int> buildTransactionsXlsx(List<TransactionModel> transactions) {
  final sorted = [...transactions]..sort((a, b) => a.date.compareTo(b.date));

  final excel = Excel.createExcel();
  excel.rename(excel.getDefaultSheet()!, _xlsxSheetName);
  final sheet = excel[_xlsxSheetName];

  final headerStyle = CellStyle(bold: true);
  final dateStyle = CellStyle(
    numberFormat: const CustomDateTimeNumFormat(formatCode: 'dd/mm/yyyy'),
  );
  final valueStyle = CellStyle(numberFormat: NumFormat.standard_4);

  for (var col = 0; col < _csvHeader.length; col++) {
    sheet.updateCell(
      CellIndex.indexByColumnRow(columnIndex: col, rowIndex: 0),
      TextCellValue(_csvHeader[col]),
      cellStyle: headerStyle,
    );
  }

  for (var i = 0; i < sorted.length; i++) {
    final tx = sorted[i];
    final row = i + 1;
    CellIndex at(int col) =>
        CellIndex.indexByColumnRow(columnIndex: col, rowIndex: row);

    sheet.updateCell(
      at(0),
      DateCellValue.fromDateTime(tx.date),
      cellStyle: dateStyle,
    );
    sheet.updateCell(at(1), TextCellValue(tx.title));
    sheet.updateCell(
      at(2),
      TextCellValue(tx.type == TransactionType.income ? 'Receita' : 'Despesa'),
    );
    sheet.updateCell(at(3), TextCellValue(tx.category));
    sheet.updateCell(at(4), DoubleCellValue(tx.value), cellStyle: valueStyle);
    sheet.updateCell(at(5), TextCellValue(tx.description));
  }

  const widths = [12.0, 28.0, 10.0, 18.0, 14.0, 40.0];
  for (var col = 0; col < widths.length; col++) {
    sheet.setColumnWidth(col, widths[col]);
  }

  return excel.encode()!;
}
