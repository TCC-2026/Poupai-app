import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../transactions/models/transaction_model.dart';

enum _PeriodMode { week, weeks }

class _Bar {
  final String label;
  final double value;
  final bool isPlaceholder;

  _Bar({required this.label, required this.value, this.isPlaceholder = false});
}

/// Card de resumo de gastos no estilo "hero stat": valor total + variação
/// percentual vs. período anterior, com um mini gráfico de barras em pílula.
/// Alterna entre "Semana" (por dia) e "Semanas" (últimas [weeksCount] semanas).
class SpendingSummaryCard extends StatefulWidget {
  final List<TransactionModel> transactions;

  const SpendingSummaryCard({super.key, required this.transactions});

  @override
  State<SpendingSummaryCard> createState() => _SpendingSummaryCardState();
}

class _SpendingSummaryCardState extends State<SpendingSummaryCard> {
  static const int weeksCount = 4;
  static const double maxBarHeight = 120;

  _PeriodMode _mode = _PeriodMode.week;

  DateTime _mondayOf(DateTime date) => date.subtract(Duration(days: date.weekday - 1));

  double _sumExpenses(DateTime start, DateTime endExclusive) {
    return widget.transactions
        .where((tx) =>
            tx.type == TransactionType.expense &&
            !tx.date.isBefore(start) &&
            tx.date.isBefore(endExclusive))
        .fold<double>(0, (sum, tx) => sum + tx.value);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final today = DateTime.now();
    final todayDate = DateTime(today.year, today.month, today.day);

    final textSecondary = isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;
    final textTertiary = isDark ? AppColors.textTertiaryDark : AppColors.textSecondaryLight.withValues(alpha: 0.6);
    final gridColor = isDark ? Colors.white.withValues(alpha: 0.08) : Colors.black.withValues(alpha: 0.06);

    final String title;
    final double total;
    final double previousTotal;
    final List<_Bar> bars;

    if (_mode == _PeriodMode.week) {
      final monday = _mondayOf(todayDate);
      const dayLabels = ['Seg', 'Ter', 'Qua', 'Qui', 'Sex', 'Sáb', 'Dom'];
      bars = List.generate(7, (i) {
        final day = monday.add(Duration(days: i));
        final isFuture = day.isAfter(todayDate);
        final value = isFuture ? 0.0 : _sumExpenses(day, day.add(const Duration(days: 1)));
        return _Bar(label: dayLabels[i], value: value, isPlaceholder: isFuture);
      });

      title = 'Gastos essa semana';
      total = _sumExpenses(monday, todayDate.add(const Duration(days: 1)));

      final prevMonday = monday.subtract(const Duration(days: 7));
      final prevEnd = todayDate.subtract(const Duration(days: 7)).add(const Duration(days: 1));
      previousTotal = _sumExpenses(prevMonday, prevEnd);
    } else {
      final currentMonday = _mondayOf(todayDate);
      bars = List.generate(weeksCount, (i) {
        final weeksAgo = weeksCount - 1 - i;
        final start = currentMonday.subtract(Duration(days: 7 * weeksAgo));
        final end = start.add(const Duration(days: 7));
        return _Bar(label: DateFormat('dd/MM').format(start), value: _sumExpenses(start, end));
      });

      title = 'Gastos nas últimas $weeksCount semanas';
      final periodStart = currentMonday.subtract(Duration(days: 7 * (weeksCount - 1)));
      final periodEnd = currentMonday.add(const Duration(days: 7));
      total = _sumExpenses(periodStart, periodEnd);

      final prevPeriodStart = periodStart.subtract(Duration(days: 7 * weeksCount));
      previousTotal = _sumExpenses(prevPeriodStart, periodStart);
    }

    double? deltaPercent;
    bool deltaIsIncrease = false;
    if (previousTotal > 0) {
      deltaPercent = ((total - previousTotal) / previousTotal) * 100;
      deltaIsIncrease = total > previousTotal;
    }

    final maxVal = bars.fold<double>(0, (m, b) => b.value > m ? b.value : m);
    final axisTop = maxVal <= 0 ? 200.0 : maxVal * 1.3;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark
              ? AppColors.primary.withValues(alpha: 0.2)
              : AppColors.primary.withValues(alpha: 0.1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(title, style: GoogleFonts.inter(color: textSecondary, fontSize: 14)),
              ),
              _buildToggle(textSecondary),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                CurrencyFormatter.format(total),
                style: GoogleFonts.inter(
                  color: theme.colorScheme.onSurface,
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                  letterSpacing: -0.5,
                ),
              ),
              if (deltaPercent != null) ...[
                const SizedBox(width: 8),
                Padding(
                  padding: const EdgeInsets.only(bottom: 5),
                  child: Row(
                    children: [
                      Icon(
                        deltaIsIncrease ? Icons.arrow_upward : Icons.arrow_downward,
                        size: 16,
                        color: deltaIsIncrease ? AppColors.negative : AppColors.positive,
                      ),
                      Text(
                        '${deltaPercent.abs().toStringAsFixed(0)}%',
                        style: GoogleFonts.inter(
                          color: deltaIsIncrease ? AppColors.negative : AppColors.positive,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 24),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: SizedBox(
                  height: 160,
                  child: Stack(
                    children: [
                      Positioned(
                        top: 0,
                        left: 0,
                        right: 0,
                        child: Container(height: 1, color: gridColor),
                      ),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: bars.map((bar) => Expanded(
                          child: _buildBarColumn(bar, axisTop, textTertiary),
                        )).toList(),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'R\$ ${axisTop.toInt()}',
                style: GoogleFonts.inter(color: textTertiary, fontSize: 11),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBarColumn(_Bar bar, double axisTop, Color textTertiary) {
    final heightFraction = axisTop <= 0 ? 0.0 : (bar.value / axisTop).clamp(0.0, 1.0);
    final barHeight = bar.value > 0 ? (maxBarHeight * heightFraction).clamp(6.0, maxBarHeight) : 0.0;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          if (bar.isPlaceholder)
            Container(
              height: 24,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: textTertiary.withValues(alpha: 0.4), width: 1.5),
              ),
            )
          else
            Container(
              height: barHeight,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          const SizedBox(height: 8),
          Text(bar.label, style: GoogleFonts.inter(color: textTertiary, fontSize: 11)),
        ],
      ),
    );
  }

  Widget _buildToggle(Color textSecondary) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(30),
      ),
      padding: const EdgeInsets.all(3),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildToggleBtn('Semana', _PeriodMode.week, textSecondary),
          _buildToggleBtn('Semanas', _PeriodMode.weeks, textSecondary),
        ],
      ),
    );
  }

  Widget _buildToggleBtn(String label, _PeriodMode mode, Color textSecondary) {
    final ativo = _mode == mode;
    return GestureDetector(
      onTap: () => setState(() => _mode = mode),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: ativo ? AppColors.primary.withValues(alpha: 0.15) : Colors.transparent,
          borderRadius: BorderRadius.circular(30),
        ),
        child: Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: ativo ? AppColors.primary : textSecondary,
          ),
        ),
      ),
    );
  }
}
