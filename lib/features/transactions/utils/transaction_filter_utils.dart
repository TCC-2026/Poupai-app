import '../../../core/constants/app_categories.dart';
import '../models/transaction_model.dart';

/// Tipo de lançamento escolhido nas abas do Extrato.
enum TransactionTypeFilter { all, income, expense }

/// Chave `YYYY-MM` do mês de uma data — mesmo formato do seletor de mês.
String monthKeyOf(DateTime date) =>
    '${date.year}-${date.month.toString().padLeft(2, '0')}';

const _monthNames = [
  'Janeiro', 'Fevereiro', 'Março', 'Abril', 'Maio', 'Junho',
  'Julho', 'Agosto', 'Setembro', 'Outubro', 'Novembro', 'Dezembro',
];

/// "2026-12" → "Dezembro 2026".
String monthLabelLong(String ym) {
  final parts = ym.split('-');
  return '${_monthNames[int.parse(parts[1]) - 1]} ${parts[0]}';
}

/// Mês vizinho de [current] na lista [monthsDesc] (do mais novo para o mais
/// antigo — só os meses com lançamentos). `older: true` é a setinha ‹.
/// Devolve `null` na ponta da lista ou se [current] não estiver nela.
String? adjacentMonth(List<String> monthsDesc, String current,
    {required bool older}) {
  final i = monthsDesc.indexOf(current);
  if (i < 0) return null;
  final j = older ? i + 1 : i - 1;
  if (j < 0 || j >= monthsDesc.length) return null;
  return monthsDesc[j];
}

/// Categorias mostradas nos chips para o tipo escolhido.
///
/// Em "Todos", junta receitas e despesas sem repetir nomes ("Outros" existe
/// nas duas listas e aparecia duplicado).
List<String> categoriesForTypeFilter(TransactionTypeFilter type) {
  switch (type) {
    case TransactionTypeFilter.income:
      return AppCategories.incomeCategories.keys.toList();
    case TransactionTypeFilter.expense:
      return AppCategories.expenseCategories.keys.toList();
    case TransactionTypeFilter.all:
      return {
        ...AppCategories.incomeCategories.keys,
        ...AppCategories.expenseCategories.keys,
      }.toList();
  }
}

/// Mantém só as categorias marcadas que continuam disponíveis no novo tipo
/// (ex.: "Salário" sai ao trocar para Despesas; "Outros" fica).
Set<String> keepCategoriesForType(
    Set<String> selected, TransactionTypeFilter type) {
  final available = categoriesForTypeFilter(type).toSet();
  return selected.where(available.contains).toSet();
}

/// Lançamentos do mês [month] (`YYYY-MM`) que passam na busca por título,
/// no tipo e nas categorias marcadas. Tipo e categorias se combinam.
List<TransactionModel> filterTransactions(
  List<TransactionModel> all, {
  required String month,
  String query = '',
  TransactionTypeFilter type = TransactionTypeFilter.all,
  Set<String> categories = const {},
}) {
  final q = query.trim().toLowerCase();
  return all.where((t) {
    if (monthKeyOf(t.date) != month) return false;
    if (q.isNotEmpty && !t.title.toLowerCase().contains(q)) return false;
    if (type == TransactionTypeFilter.income &&
        t.type != TransactionType.income) {
      return false;
    }
    if (type == TransactionTypeFilter.expense &&
        t.type != TransactionType.expense) {
      return false;
    }
    if (categories.isNotEmpty && !categories.contains(t.category)) {
      return false;
    }
    return true;
  }).toList();
}
