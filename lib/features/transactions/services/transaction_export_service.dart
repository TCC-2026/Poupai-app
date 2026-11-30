import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../models/transaction_model.dart';
import '../utils/transaction_export_utils.dart';

/// Grava o extrato em um arquivo temporário e abre o compartilhamento do
/// sistema (WhatsApp, e-mail, Drive, "Salvar em arquivos"...).
class TransactionExportService {
  Future<void> shareCsv(
    List<TransactionModel> transactions, {
    required String fileName,
  }) async {
    final bytes = encodeCsvUtf8WithBom(buildTransactionsCsv(transactions));
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/$fileName');
    await file.writeAsBytes(bytes, flush: true);

    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: 'text/csv')],
        subject: 'Extrato Poupai',
      ),
    );
  }
}
