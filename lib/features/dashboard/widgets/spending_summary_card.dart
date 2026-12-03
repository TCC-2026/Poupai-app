import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../transactions/models/transaction_model.dart';
import '../utils/spending_period_utils.dart';
import 'spending_bars_chart.dart';

enum _PeriodMode { week, month }

/// Card de resumo de gastos no estilo "hero stat": valor total + variação
/// percentual vs. período anterior, com um mini gráfico de barras em pílula.
/// Alterna entre "Semana" (Dom→Sáb, uma barra por dia) e "Mês" (uma barra por
/// semana do mês), com setinhas para navegar entre períodos passados.
class SpendingSummaryCard extends StatefulWidget {
  final List<TransactionModel> transactions;

  const SpendingSummaryCard({super.key, required this.transactions});

  @override
  State<SpendingSummaryCard> createState() => _SpendingSummaryCardState();
}

class _SpendingSummaryCardState extends State<SpendingSummaryCard> {
  _PeriodMode _mode = _PeriodMode.week;

  /// 0 = período atual, −1 = anterior, e assim por diante.
  int _offset = 0;

  SpendingSummary _buildSummary(DateTime today) {
    if (_mode == _PeriodMode.week) {
      final s = sundayOf(today);
      return buildWeekSummary(
        widget.transactions,
        weekStart: DateTime(s.year, s.month, s.day + 7 * _offset),
        today: today,
      );
    }
    final month = DateTime(today.year, today.month + _offset);
    return buildMonthSummary(
      widget.transactions,
      year: month.year,
      month: month.month,
      today: today,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final textSecondary = isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;
    final textTertiary = isDark ? AppColors.textTertiaryDark : AppColors.textSecondaryLight.withValues(alpha: 0.6);
    final gridColor = isDark ? Colors.white.withValues(alpha: 0.08) : Colors.black.withValues(alpha: 0.06);

    final summary = _buildSummary(DateTime.now());
    final deltaPercent = summary.deltaPercent;
    final deltaIsIncrease = deltaPercent != null && deltaPercent > 0;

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
                child: Text(summary.title, style: GoogleFonts.inter(color: textSecondary, fontSize: 14)),
              ),
              _buildToggle(textSecondary),
            ],
          ),
          const SizedBox(height: 4),
          _buildPeriodNavigator(summary.periodLabel, textSecondary, textTertiary),
          const SizedBox(height: 4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                CurrencyFormatter.format(summary.total),
                style: GoogleFonts.inter(
                  color: theme.colorScheme.onSurface,
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                  letterSpacing: -0.5,
                ),
              ),
              if (deltaPercent != null) ...[
                const SizedBox(width: 8),
                _withDeltaExplanation(
                  summary,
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
                ),
              ],
            ],
          ),
          if (deltaPercent != null)
            _withDeltaExplanation(
              summary,
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'vs. ${summary.comparisonLabel}',
                    style: GoogleFonts.inter(color: textTertiary, fontSize: 12),
                  ),
                  const SizedBox(width: 4),
                  Icon(Icons.info_outline, size: 13, color: textTertiary),
                ],
              ),
            ),
          const SizedBox(height: 24),
          SpendingBarsChart(
            // Trocar de aba/período recria o gráfico e fecha o balão.
            key: ValueKey('${_mode.name}$_offset'),
            bars: summary.bars,
            textStyle: GoogleFonts.inter(),
            labelColor: textTertiary,
            gridColor: gridColor,
          ),
        ],
      ),
    );
  }

  /// Tocar na % ou no "vs. …" explica com o que o gasto está sendo comparado.
  Widget _withDeltaExplanation(SpendingSummary summary, Widget child) {
    final label = summary.comparisonLabel;
    final isWeek = _mode == _PeriodMode.week;
    final isCurrent = _offset == 0;
    final String comparedTo;
    if (isWeek) {
      comparedTo = isCurrent
          ? '$label: a semana passada até o mesmo dia da semana.'
          : '$label: a semana anterior inteira.';
    } else {
      comparedTo = isCurrent
          ? '$label: o mês passado até o mesmo dia do mês.'
          : '$label: o mês anterior inteiro.';
    }
    return Tooltip(
      triggerMode: TooltipTriggerMode.tap,
      showDuration: const Duration(seconds: 5),
      preferBelow: false,
      message: 'Variação do gasto comparado com $comparedTo\n'
          '↑ vermelho: gastou mais  ·  ↓ verde: gastou menos',
      child: child,
    );
  }

  Widget _buildPeriodNavigator(String label, Color textSecondary, Color textTertiary) {
    final canGoForward = _offset < 0;
    return Row(
      children: [
        IconButton(
          icon: const Icon(Icons.chevron_left),
          color: textSecondary,
          visualDensity: VisualDensity.compact,
          padding: EdgeInsets.zero,
          tooltip: 'Período anterior',
          onPressed: () => setState(() => _offset--),
        ),
        Expanded(
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
              color: textSecondary,
              fontSize: 13,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
            ),
          ),
        ),
        IconButton(
          icon: const Icon(Icons.chevron_right),
          color: textSecondary,
          disabledColor: textTertiary.withValues(alpha: 0.3),
          visualDensity: VisualDensity.compact,
          padding: EdgeInsets.zero,
          tooltip: 'Próximo período',
          onPressed: canGoForward ? () => setState(() => _offset++) : null,
        ),
      ],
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
          _buildToggleBtn('Mês', _PeriodMode.month, textSecondary),
        ],
      ),
    );
  }

  Widget _buildToggleBtn(String label, _PeriodMode mode, Color textSecondary) {
    final ativo = _mode == mode;
    return GestureDetector(
      onTap: () => setState(() {
        _mode = mode;
        _offset = 0;
      }),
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
