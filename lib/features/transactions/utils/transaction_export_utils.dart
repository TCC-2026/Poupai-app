import 'dart:convert';
import 'dart:typed_data';

import 'package:intl/intl.dart';

import '../models/transaction_model.dart';

/// Funções puras de exportação do extrato (RF012).
///
/// O CSV segue o padrão do Excel em pt-BR: separador `;`, vírgula decimal,
/// quebra de linha `\r\n` e BOM UTF-8 (sem ele o Excel quebra os acentos).

const _csvHeader = ['Data', 'Título', 'Tipo', 'Categoria', 'Valor', 'Descrição'];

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
