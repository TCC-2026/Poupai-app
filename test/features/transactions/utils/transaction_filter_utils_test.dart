import 'package:flutter_test/flutter_test.dart';
import 'package:poupai/features/transactions/models/transaction_model.dart';
import 'package:poupai/features/transactions/utils/transaction_filter_utils.dart';

TransactionModel _tx(
  String id, {
  String title = 'Item',
  TransactionType type = TransactionType.expense,
  String category = 'Alimentação',
  DateTime? date,
}) =>
    TransactionModel(
      id: id,
      title: title,
      value: 10,
      date: date ?? DateTime(2026, 12, 3),
      category: category,
      type: type,
    );

List<String> _ids(List<TransactionModel> list) =>
    list.map((t) => t.id).toList();

void main() {
  group('categoriesForTypeFilter', () {
    test('Todos não repete "Outros"', () {
      final all = categoriesForTypeFilter(TransactionTypeFilter.all);
      expect(all.where((c) => c == 'Outros').length, 1);
      expect(all.toSet().length, all.length);
      expect(all, containsAll(['Salário', 'Alimentação', 'Viagem']));
    });

    test('Receitas só tem categorias de receita', () {
      final income = categoriesForTypeFilter(TransactionTypeFilter.income);
      expect(income, contains('Salário'));
      expect(income, contains('Outros'));
      expect(income, isNot(contains('Alimentação')));
    });

    test('Despesas só tem categorias de despesa', () {
      final expense = categoriesForTypeFilter(TransactionTypeFilter.expense);
      expect(expense, contains('Alimentação'));
      expect(expense, contains('Outros'));
      expect(expense, isNot(contains('Salário')));
    });
  });

  group('keepCategoriesForType', () {
    test('ao trocar para Despesas, tira categoria de receita e mantém Outros',
        () {
      final kept = keepCategoriesForType(
          {'Salário', 'Outros', 'Lazer'}, TransactionTypeFilter.expense);
      expect(kept, {'Outros', 'Lazer'});
    });

    test('em Todos mantém tudo', () {
      final kept = keepCategoriesForType(
          {'Salário', 'Lazer'}, TransactionTypeFilter.all);
      expect(kept, {'Salário', 'Lazer'});
    });
  });

  group('filterTransactions', () {
    final txs = [
      _tx('salario',
          title: 'Salário dezembro',
          type: TransactionType.income,
          category: 'Salário'),
      _tx('outros-receita',
          title: 'Pix recebido',
          type: TransactionType.income,
          category: 'Outros'),
      _tx('mercado', title: 'Mercado', category: 'Alimentação'),
      _tx('cinema', title: 'Cinema', category: 'Lazer'),
      _tx('outros-despesa', title: 'Presente', category: 'Outros'),
      _tx('mes-passado',
          title: 'Mercado', date: DateTime(2026, 11, 28)),
    ];

    test('só o mês escolhido', () {
      final r = filterTransactions(txs, month: '2026-11');
      expect(_ids(r), ['mes-passado']);
    });

    test('sem filtros traz tudo do mês', () {
      final r = filterTransactions(txs, month: '2026-12');
      expect(r.length, 5);
    });

    test('tipo Receitas', () {
      final r = filterTransactions(txs,
          month: '2026-12', type: TransactionTypeFilter.income);
      expect(_ids(r), ['salario', 'outros-receita']);
    });

    test('tipo e categoria se combinam: Despesas + Outros', () {
      final r = filterTransactions(txs,
          month: '2026-12',
          type: TransactionTypeFilter.expense,
          categories: {'Outros'});
      expect(_ids(r), ['outros-despesa']);
    });

    test('Outros em Todos traz os de receita e de despesa', () {
      final r = filterTransactions(txs,
          month: '2026-12', categories: {'Outros'});
      expect(_ids(r), ['outros-receita', 'outros-despesa']);
    });

    test('várias categorias', () {
      final r = filterTransactions(txs,
          month: '2026-12', categories: {'Alimentação', 'Lazer'});
      expect(_ids(r), ['mercado', 'cinema']);
    });

    test('busca por título ignora maiúsculas e espaços nas pontas', () {
      final r = filterTransactions(txs, month: '2026-12', query: '  MERC ');
      expect(_ids(r), ['mercado']);
    });
  });
}
