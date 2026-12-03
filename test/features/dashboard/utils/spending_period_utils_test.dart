import 'package:flutter_test/flutter_test.dart';
import 'package:poupai/core/utils/currency_formatter.dart';
import 'package:poupai/features/dashboard/utils/spending_period_utils.dart';
import 'package:poupai/features/transactions/models/transaction_model.dart';

TransactionModel _tx(TransactionType type, double value, DateTime date) =>
    TransactionModel(
      id: 'test',
      title: 'Teste',
      value: value,
      date: date,
      category: 'Outros',
      type: type,
    );

TransactionModel _exp(double value, DateTime date) =>
    _tx(TransactionType.expense, value, date);

TransactionModel _inc(double value, DateTime date) =>
    _tx(TransactionType.income, value, date);

void main() {
  group('sundayOf', () {
    test('quarta 02/12/2026 → domingo 29/11/2026', () {
      expect(sundayOf(DateTime(2026, 12, 2)), DateTime(2026, 11, 29));
    });
    test('domingo devolve o próprio dia', () {
      expect(sundayOf(DateTime(2026, 11, 29)), DateTime(2026, 11, 29));
    });
    test('descarta a hora', () {
      expect(sundayOf(DateTime(2026, 12, 2, 15, 30)), DateTime(2026, 11, 29));
    });
  });

  group('weeksOfMonth', () {
    test('março de 2026: 5 semanas, de 01/03 a 04/04', () {
      final w = weeksOfMonth(2026, 3);
      expect(w.length, 5);
      expect(w.first.start, DateTime(2026, 3, 1));
      expect(w.last.start, DateTime(2026, 3, 29));
      expect(w.last.endExclusive, DateTime(2026, 4, 5));
    });
    test('abril de 2026 começa na semana de 29/03', () {
      final w = weeksOfMonth(2026, 4);
      expect(w.length, 5);
      expect(w.first.start, DateTime(2026, 3, 29));
      expect(w.last.start, DateTime(2026, 4, 26));
    });
    test('agosto de 2026 tem 6 semanas', () {
      final w = weeksOfMonth(2026, 8);
      expect(w.length, 6);
      expect(w.first.start, DateTime(2026, 7, 26));
      expect(w.last.start, DateTime(2026, 8, 30));
    });
    test('fevereiro de 2026 tem exatamente 4 semanas', () {
      final w = weeksOfMonth(2026, 2);
      expect(w.length, 4);
      expect(w.first.start, DateTime(2026, 2, 1));
      expect(w.last.endExclusive, DateTime(2026, 3, 1));
    });
    test('dezembro de 2026 e janeiro de 2027 compartilham a semana 27/12', () {
      expect(weeksOfMonth(2026, 12).last.start, DateTime(2026, 12, 27));
      expect(weeksOfMonth(2027, 1).first.start, DateTime(2026, 12, 27));
    });
  });

  group('buildMonthSummary', () {
    final today = DateTime(2026, 4, 15);
    final txs = [
      _exp(100, DateTime(2026, 3, 2)),
      _exp(50, DateTime(2026, 3, 31)),
      _exp(30, DateTime(2026, 4, 2)),
      _exp(20, DateTime(2026, 2, 27)),
      _inc(999, DateTime(2026, 3, 10)),
    ];

    test(
      'março (passado): total do mês do calendário e semana 5 em dois tons',
      () {
        final s = buildMonthSummary(txs, year: 2026, month: 3, today: today);
        expect(s.title, 'Gastos do mês');
        expect(s.periodLabel, 'MARÇO 2026');
        expect(s.total, 150);
        expect(s.bars.length, 5);
        expect(s.bars[4].label, 'Sem 5');
        expect(s.bars[4].detailTitle, 'Semana 5 · 29/03–04/04');
        expect(s.bars[4].total, 80);
        expect(s.bars[4].inPeriod, 50);
        expect(
          s.bars[4].partialNote,
          '${CurrencyFormatter.format(50)} em março',
        );
        expect(s.bars[0].partialNote, isNull);
        expect(s.deltaPercent, 650); // (150 − 20) / 20 × 100
        expect(s.comparisonLabel, 'fevereiro');
      },
    );

    test(
      'abril (atual): semana 1 compartilhada e semanas futuras em placeholder',
      () {
        final s = buildMonthSummary(txs, year: 2026, month: 4, today: today);
        expect(s.title, 'Gastos esse mês');
        expect(s.total, 30);
        expect(s.bars[0].total, 80);
        expect(s.bars[0].inPeriod, 30);
        expect(
          s.bars[0].partialNote,
          '${CurrencyFormatter.format(30)} em abril',
        );
        expect(s.bars[2].isPlaceholder, isFalse); // semana de 12/04 contém hoje
        expect(s.bars[3].isPlaceholder, isTrue);
        expect(s.bars[4].isPlaceholder, isTrue);
      },
    );

    test('ignora despesas depois de hoje', () {
      final s = buildMonthSummary(
        [...txs, _exp(500, DateTime(2026, 4, 20))],
        year: 2026,
        month: 4,
        today: today,
      );
      expect(s.total, 30);
      expect(s.bars[3].total, 0);
    });

    test('mês atual compara com o mês anterior até o mesmo dia', () {
      final s = buildMonthSummary(
        [
          _exp(40, DateTime(2026, 2, 10)),
          _exp(60, DateTime(2026, 2, 20)),
          _exp(80, DateTime(2026, 3, 5)),
        ],
        year: 2026,
        month: 3,
        today: DateTime(2026, 3, 15),
      );
      expect(s.deltaPercent, 100);
      expect(s.comparisonLabel, '01/02–15/02');
    });

    test('dia 31 limita ao último dia do mês anterior', () {
      final s = buildMonthSummary(
        [_exp(40, DateTime(2026, 2, 28)), _exp(80, DateTime(2026, 3, 5))],
        year: 2026,
        month: 3,
        today: DateTime(2026, 3, 31),
      );
      expect(s.deltaPercent, 100);
      expect(s.comparisonLabel, '01/02–28/02');
    });

    test('deltaPercent é null quando o mês anterior não teve gastos', () {
      final s = buildMonthSummary(
        [_exp(80, DateTime(2026, 3, 5))],
        year: 2026,
        month: 3,
        today: DateTime(2026, 3, 15),
      );
      expect(s.deltaPercent, isNull);
    });

    test('no dia 1º compara só com o dia 1º do mês anterior', () {
      final s = buildMonthSummary(
        [],
        year: 2026,
        month: 3,
        today: DateTime(2026, 3, 1),
      );
      expect(s.comparisonLabel, '01/02');
    });
  });

  group('buildWeekSummary', () {
    final today = DateTime(2026, 12, 2);
    final txs = [
      _exp(25, DateTime(2026, 11, 30)),
      _exp(10, DateTime(2026, 12, 2)),
      _exp(70, DateTime(2026, 11, 23)),
      _exp(100, DateTime(2026, 11, 27)),
    ];

    test(
      'semana atual: Dom→Sáb, dias futuros em placeholder, compara até o mesmo dia',
      () {
        final s = buildWeekSummary(
          txs,
          weekStart: DateTime(2026, 11, 29),
          today: today,
        );
        expect(s.title, 'Gastos essa semana');
        expect(s.periodLabel, '29/11 – 05/12');
        expect(s.bars.map((b) => b.label), [
          'Dom',
          'Seg',
          'Ter',
          'Qua',
          'Qui',
          'Sex',
          'Sáb',
        ]);
        expect(s.bars[2].detailTitle, 'Ter, 01/12');
        expect(s.bars.where((b) => b.isPlaceholder).length, 3);
        expect(s.total, 35);
        expect(
          s.deltaPercent,
          -50,
        ); // anterior: 22/11–25/11 = 70 (27/11 fica fora)
        expect(s.comparisonLabel, '22/11–25/11');
        expect(
          s.bars.every((b) => b.partialNote == null && b.inPeriod == b.total),
          isTrue,
        );
      },
    );

    test('semana passada: inteira, sem placeholder', () {
      final s = buildWeekSummary(
        txs,
        weekStart: DateTime(2026, 11, 22),
        today: today,
      );
      expect(s.title, 'Gastos da semana');
      expect(s.total, 170);
      expect(s.comparisonLabel, '15/11–21/11');
      expect(s.bars.any((b) => b.isPlaceholder), isFalse);
    });

    test('semana que vira o ano', () {
      final s = buildWeekSummary(
        [],
        weekStart: DateTime(2026, 12, 27),
        today: DateTime(2027, 1, 2),
      );
      expect(s.periodLabel, '27/12 – 02/01');
    });
  });

  group('niceAxisTop', () {
    test('arredonda para o próximo valor redondo', () {
      expect(niceAxisTop(188), 200);
      expect(niceAxisTop(145), 150);
      expect(niceAxisTop(230), 250);
      expect(niceAxisTop(1234), 1500);
      expect(niceAxisTop(52), 60);
    });
    test('valor já redondo fica igual', () {
      expect(niceAxisTop(200), 200);
      expect(niceAxisTop(1000), 1000);
    });
    test('sem gastos usa 200', () => expect(niceAxisTop(0), 200));
    test('valores pequenos usam no mínimo 10', () {
      expect(niceAxisTop(3), 10);
    });
  });

  group('formatAxisValue', () {
    test('inteiro sem casas', () => expect(formatAxisValue(200), 'R\$ 200'));
    test('fração com vírgula', () => expect(formatAxisValue(7.5), 'R\$ 7,5'));
    test('mil abreviado', () {
      expect(formatAxisValue(1500), 'R\$ 1,5 mil');
      expect(formatAxisValue(2000), 'R\$ 2 mil');
      expect(formatAxisValue(1250), 'R\$ 1,25 mil');
    });
  });
}
