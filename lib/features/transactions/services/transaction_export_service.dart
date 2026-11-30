import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../models/transaction_model.dart';
import '../utils/transaction_export_utils.dart';

enum ExportFormat { xlsx, csv }

/// Grava o extrato em um arquivo temporário e abre o compartilhamento do
/// sistema (WhatsApp, e-mail, Drive, "Salvar em arquivos"...).
class TransactionExportService {
  /// [baseName] é o nome do arquivo sem extensão; a extensão vem do formato.
  Future<void> share(
    List<TransactionModel> transactions, {
    required ExportFormat format,
    required String baseName,
  }) async {
    final (bytes, extension, mimeType) = switch (format) {
      ExportFormat.xlsx => (
        buildTransactionsXlsx(transactions),
        'xlsx',
        'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
      ),
      ExportFormat.csv => (
        encodeCsvUtf8WithBom(buildTransactionsCsv(transactions)),
        'csv',
        'text/csv',
      ),
    };

    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/$baseName.$extension');
    await file.writeAsBytes(bytes, flush: true);

    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: mimeType)],
        subject: 'Extrato Poupai',
      ),
    );
  }
}
