import 'package:flutter_test/flutter_test.dart';
import 'package:poupai/features/profile/utils/profile_synthesis_utils.dart';
import 'package:poupai/features/transactions/models/transaction_model.dart';

TransactionModel _tx({
  required TransactionType type,
  required double value,
  required DateTime date,
}) =>
    TransactionModel(
      id: 'test',
      titulo: 'Teste',
      value: value,
      date: date,
      category: 'Outros',
      type: type,
      description: '',
    );

void main() {
  final jan = DateTime(2026, 1, 10);
  final mar = DateTime(2026, 3, 5);
  final mai = DateTime(2026, 5, 15);
  final agora = DateTime(2026, 5, 21);

  final txs = [
    _tx(type: TransactionType.income, value: 1000, date: jan),
    _tx(type: TransactionType.expense, value: 400, date: mar),
    _tx(type: TransactionType.income, value: 500, date: mai),
    _tx(type: TransactionType.expense, value: 200, date: mai),
  ];

  group('filtrarPorPeriodo', () {
    test('modo ano retorna todas as transações do ano corrente', () {
      final resultado = filtrarPorPeriodo(txs, true, agora);
      expect(resultado.length, 4);
    });

    test('modo mês retorna apenas as transações do mês corrente', () {
      final resultado = filtrarPorPeriodo(txs, false, agora);
      expect(resultado.length, 2);
    });

    test('modo ano exclui transações de outro ano', () {
      final outroAno = [
        _tx(type: TransactionType.income, value: 100, date: DateTime(2025, 12, 1))
      ];
      expect(filtrarPorPeriodo(outroAno, true, agora), isEmpty);
    });

    test('modo mês inclui último dia do mês e exclui primeiro dia do próximo', () {
      final ultimoDia = _tx(type: TransactionType.income, value: 100, date: DateTime(2026, 5, 31));
      final proximoMes = _tx(type: TransactionType.income, value: 50, date: DateTime(2026, 6, 1));
      final resultado = filtrarPorPeriodo([ultimoDia, proximoMes], false, agora);
      expect(resultado.length, 1);
      expect(resultado.first.date, DateTime(2026, 5, 31));
    });
  });

  group('calcSubtitulo', () {
    test('modo mês retorna mês e ano atual', () {
      expect(calcSubtitulo([], false, agora), 'mai 2026');
    });

    test('modo ano com transações de jan a mai retorna intervalo', () {
      final filtradas = filtrarPorPeriodo(txs, true, agora);
      expect(calcSubtitulo(filtradas, true, agora), 'jan–mai 2026');
    });

    test('modo ano sem transações retorna só o ano', () {
      expect(calcSubtitulo([], true, agora), '2026');
    });

    test('modo ano com única transação no mês atual retorna mês e ano', () {
      final filtradas = [_tx(type: TransactionType.income, value: 100, date: mai)];
      expect(calcSubtitulo(filtradas, true, agora), 'mai 2026');
    });

    test('modo ano com transação só em janeiro retorna apenas o mês e ano', () {
      final agoraJan = DateTime(2026, 1, 21);
      final somenteJan = [_tx(type: TransactionType.income, value: 100, date: DateTime(2026, 1, 1))];
      expect(calcSubtitulo(somenteJan, true, agoraJan), 'jan 2026');
    });
  });

  group('calcLabelSecao', () {
    test('modo ano retorna RESUMO + ano', () {
      expect(calcLabelSecao(true, agora), 'RESUMO 2026');
    });

    test('modo mês retorna RESUMO + mês maiúsculo + ano', () {
      expect(calcLabelSecao(false, agora), 'RESUMO MAI 2026');
    });
  });

  group('pluralLancamento', () {
    test('retorna singular quando n = 1', () {
      expect(pluralLancamento(1), '1 lançamento');
    });

    test('retorna plural quando n = 0', () {
      expect(pluralLancamento(0), '0 lançamentos');
    });

    test('retorna plural quando n > 1', () {
      expect(pluralLancamento(5), '5 lançamentos');
    });
  });
}
