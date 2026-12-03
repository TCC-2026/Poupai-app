import 'dart:math' as math;

import '../../../core/utils/currency_formatter.dart';
import '../../transactions/models/transaction_model.dart';

/// Semana de domingo (inclusive) até o domingo seguinte (exclusivo).
class WeekRange {
  final DateTime start;
  final DateTime endExclusive;

  const WeekRange(this.start, this.endExclusive);
}

/// Uma barra do card de gastos.
class SpendingBar {
  /// Rótulo do eixo: 'Dom'… na aba Semana, 'Sem 1'… na aba Mês.
  final String label;

  /// Título do balão: 'Ter, 01/12' ou 'Semana 5 · 29/03–04/04'.
  final String detailTitle;

  /// Altura da barra: o dia ou a semana inteira, até hoje.
  final double total;

  /// Parte da barra em cor normal (dias do período exibido).
  /// Na aba Semana é igual a [total].
  final double inPeriod;

  /// `'R$ X em março'` quando a semana cruza o mês; senão null.
  final String? partialNote;

  /// Período inteiro depois de hoje (desenhado tracejado, sem balão).
  final bool isPlaceholder;

  const SpendingBar({
    required this.label,
    required this.detailTitle,
    required this.total,
    required this.inPeriod,
    this.partialNote,
    this.isPlaceholder = false,
  });
}

/// Tudo o que o card precisa para desenhar um período.
class SpendingSummary {
  final String title;
  final String periodLabel;
  final double total;

  /// Variação % contra o período anterior; null quando o anterior somou 0.
  final double? deltaPercent;

  /// Com o que [deltaPercent] compara: '22/11–25/11', '01/02' ou 'fevereiro'.
  final String comparisonLabel;
  final List<SpendingBar> bars;

  const SpendingSummary({
    required this.title,
    required this.periodLabel,
    required this.total,
    required this.deltaPercent,
    required this.comparisonLabel,
    required this.bars,
  });
}

const _weekdayLabels = ['Dom', 'Seg', 'Ter', 'Qua', 'Qui', 'Sex', 'Sáb'];

const _monthNames = [
  'janeiro',
  'fevereiro',
  'março',
  'abril',
  'maio',
  'junho',
  'julho',
  'agosto',
  'setembro',
  'outubro',
  'novembro',
  'dezembro',
];

DateTime _dayOnly(DateTime d) => DateTime(d.year, d.month, d.day);

DateTime _addDays(DateTime d, int days) =>
    DateTime(d.year, d.month, d.day + days);

String _two(int n) => n.toString().padLeft(2, '0');

String _ddMM(DateTime d) => '${_two(d.day)}/${_two(d.month)}';

DateTime _minDate(DateTime a, DateTime b) => a.isBefore(b) ? a : b;

DateTime _maxDate(DateTime a, DateTime b) => a.isAfter(b) ? a : b;

/// Soma as despesas em [start, endExclusive), ignorando o que vem depois de
/// [today].
double _sum(
  List<TransactionModel> txs,
  DateTime start,
  DateTime endExclusive,
  DateTime today,
) {
  final cutoff = _minDate(endExclusive, _addDays(_dayOnly(today), 1));
  var total = 0.0;
  for (final t in txs) {
    if (t.type != TransactionType.expense) continue;
    if (t.date.isBefore(start) || !t.date.isBefore(cutoff)) continue;
    total += t.value;
  }
  return total;
}

/// 'dd/MM–dd/MM' do intervalo [start, endExclusive), ou só 'dd/MM' se for um dia.
String _rangeLabel(DateTime start, DateTime endExclusive) {
  final last = _addDays(endExclusive, -1);
  return last == start ? _ddMM(start) : '${_ddMM(start)}–${_ddMM(last)}';
}

double? _delta(double current, double previous) =>
    previous == 0 ? null : (current - previous) / previous * 100;

/// Domingo da semana de [date], sem hora.
DateTime sundayOf(DateTime date) {
  final d = _dayOnly(date);
  return _addDays(d, -(d.weekday % 7));
}

/// Semanas Dom→Sáb que têm ao menos um dia do mês, em ordem (4 a 6).
List<WeekRange> weeksOfMonth(int year, int month) {
  final lastDay = DateTime(year, month + 1, 0);
  final weeks = <WeekRange>[];
  var start = sundayOf(DateTime(year, month, 1));
  while (!start.isAfter(lastDay)) {
    final end = _addDays(start, 7);
    weeks.add(WeekRange(start, end));
    start = end;
  }
  return weeks;
}

/// Resumo da semana que começa em [weekStart] (um domingo).
SpendingSummary buildWeekSummary(
  List<TransactionModel> txs, {
  required DateTime weekStart,
  required DateTime today,
}) {
  final start = _dayOnly(weekStart);
  final end = _addDays(start, 7);
  final todayDay = _dayOnly(today);
  final isCurrent = start == sundayOf(today);

  final bars = <SpendingBar>[];
  for (var i = 0; i < 7; i++) {
    final day = _addDays(start, i);
    final value = _sum(txs, day, _addDays(day, 1), today);
    bars.add(
      SpendingBar(
        label: _weekdayLabels[i],
        detailTitle: '${_weekdayLabels[i]}, ${_ddMM(day)}',
        total: value,
        inPeriod: value,
        isPlaceholder: day.isAfter(todayDay),
      ),
    );
  }

  final total = _sum(txs, start, end, today);
  final prevStart = _addDays(start, -7);
  final prevEnd = isCurrent
      ? _addDays(prevStart, todayDay.weekday % 7 + 1)
      : start;
  final previous = _sum(txs, prevStart, prevEnd, today);

  return SpendingSummary(
    title: isCurrent ? 'Gastos essa semana' : 'Gastos da semana',
    periodLabel: '${_ddMM(start)} – ${_ddMM(_addDays(end, -1))}',
    total: total,
    deltaPercent: _delta(total, previous),
    comparisonLabel: _rangeLabel(prevStart, prevEnd),
    bars: bars,
  );
}

/// Resumo do mês [month]/[year]: topo = mês do calendário, barras = semanas
/// Dom→Sáb inteiras com a parte de outro mês separada em [SpendingBar.inPeriod].
SpendingSummary buildMonthSummary(
  List<TransactionModel> txs, {
  required int year,
  required int month,
  required DateTime today,
}) {
  final monthStart = DateTime(year, month, 1);
  final monthEnd = DateTime(year, month + 1, 1);
  final todayDay = _dayOnly(today);
  final isCurrent = today.year == year && today.month == month;
  final monthName = _monthNames[month - 1];

  final weeks = weeksOfMonth(year, month);
  final bars = <SpendingBar>[];
  for (var i = 0; i < weeks.length; i++) {
    final w = weeks[i];
    final total = _sum(txs, w.start, w.endExclusive, today);
    final inPeriod = _sum(
      txs,
      _maxDate(w.start, monthStart),
      _minDate(w.endExclusive, monthEnd),
      today,
    );
    final crossesMonth =
        w.start.isBefore(monthStart) || w.endExclusive.isAfter(monthEnd);
    bars.add(
      SpendingBar(
        label: 'Sem ${i + 1}',
        detailTitle:
            'Semana ${i + 1} · '
            '${_ddMM(w.start)}–${_ddMM(_addDays(w.endExclusive, -1))}',
        total: total,
        inPeriod: inPeriod,
        partialNote: crossesMonth
            ? '${CurrencyFormatter.format(inPeriod)} em $monthName'
            : null,
        isPlaceholder: w.start.isAfter(todayDay),
      ),
    );
  }

  final total = _sum(txs, monthStart, monthEnd, today);
  final prevStart = DateTime(year, month - 1, 1);
  final DateTime prevEnd;
  if (isCurrent) {
    final lastDayPrev = DateTime(year, month, 0).day;
    prevEnd = DateTime(year, month - 1, math.min(today.day, lastDayPrev) + 1);
  } else {
    prevEnd = monthStart;
  }
  final previous = _sum(txs, prevStart, prevEnd, today);

  return SpendingSummary(
    title: isCurrent ? 'Gastos esse mês' : 'Gastos do mês',
    periodLabel: '${monthName.toUpperCase()} $year',
    total: total,
    deltaPercent: _delta(total, previous),
    comparisonLabel: isCurrent
        ? _rangeLabel(prevStart, prevEnd)
        : _monthNames[prevStart.month - 1],
    bars: bars,
  );
}

/// Valores "redondos" (× potência de 10) aceitos no topo do eixo do gráfico.
const _niceSteps = [1.0, 1.5, 2.0, 2.5, 3.0, 4.0, 5.0, 6.0, 8.0, 10.0];

/// Topo do eixo: o menor valor redondo ≥ [maxValue] (188 → 200, 145 → 150).
/// Sem gastos devolve 200; o mínimo é 10.
double niceAxisTop(double maxValue) {
  if (maxValue <= 0) return 200;
  if (maxValue <= 10) return 10;
  final magnitude = math
      .pow(10, (math.log(maxValue) / math.ln10).floor())
      .toDouble();
  for (final step in _niceSteps) {
    final candidate = step * magnitude;
    if (candidate >= maxValue - 1e-9) return candidate;
  }
  return 10 * magnitude;
}

String _compactNumber(double value) {
  if (value == value.roundToDouble()) return value.toInt().toString();
  return value
      .toStringAsFixed(2)
      .replaceFirst(RegExp(r'0+$'), '')
      .replaceAll('.', ',');
}

/// Rótulo do eixo: 'R$ 200', 'R$ 7,5', 'R$ 1,5 mil'.
String formatAxisValue(double value) {
  if (value >= 1000) return 'R\$ ${_compactNumber(value / 1000)} mil';
  return 'R\$ ${_compactNumber(value)}';
}
