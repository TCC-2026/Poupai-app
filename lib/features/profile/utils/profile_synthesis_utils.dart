import 'package:poupai/features/transactions/models/transaction_model.dart';

const _meses = ['jan', 'fev', 'mar', 'abr', 'mai', 'jun', 'jul', 'ago', 'set', 'out', 'nov', 'dez'];

/// Filtra transações por período (ano ou mês).
/// Se [modoAno] é true, retorna todas as transações do ano de [agora].
/// Se [modoAno] é false, retorna apenas as transações do mês/ano de [agora].
List<TransactionModel> filtrarPorPeriodo(
  List<TransactionModel> txs,
  bool modoAno,
  DateTime agora,
) {
  return modoAno
      ? txs.where((tx) => tx.date.year == agora.year).toList()
      : txs.where((tx) =>
          tx.date.year == agora.year && tx.date.month == agora.month).toList();
}

/// Calcula o subtítulo exibido no cabeçalho da síntese.
/// Em modo mês: retorna "mês ano" (ex: "mai 2026").
/// Em modo ano sem transações: retorna só o ano (ex: "2026").
/// Em modo ano com transações: retorna intervalo de meses (ex: "jan–mai 2026").
String calcSubtitulo(
  List<TransactionModel> txsFiltradas,
  bool modoAno,
  DateTime agora,
) {
  if (!modoAno) return '${_meses[agora.month - 1]} ${agora.year}';
  if (txsFiltradas.isEmpty) return '${agora.year}';
  final inicio = txsFiltradas
      .map((tx) => tx.date)
      .reduce((a, b) => a.isBefore(b) ? a : b);
  if (inicio.month == agora.month) return '${_meses[agora.month - 1]} ${agora.year}';
  return '${_meses[inicio.month - 1]}–${_meses[agora.month - 1]} ${agora.year}';
}

/// Calcula o rótulo da seção (ex: "RESUMO MAI 2026" ou "RESUMO 2026").
String calcLabelSecao(bool modoAno, DateTime agora) {
  return modoAno
      ? 'RESUMO ${agora.year}'
      : 'RESUMO ${_meses[agora.month - 1].toUpperCase()} ${agora.year}';
}

/// Retorna a forma singular ou plural de "lançamento".
String pluralLancamento(int n) => n == 1 ? '1 lançamento' : '$n lançamentos';
