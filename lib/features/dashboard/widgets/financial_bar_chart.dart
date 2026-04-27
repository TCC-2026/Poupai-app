import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../transactions/models/transaction_model.dart';
import '../models/financial_entry.dart';

enum ChartFilter { month, threeMonths, sixMonths, twelveMonths, year, max }

class FinancialBarChart extends StatefulWidget {
  final List<TransactionModel> transactions;

  const FinancialBarChart({super.key, required this.transactions});

  @override
  State<FinancialBarChart> createState() => _FinancialBarChartState();
}

class _FinancialBarChartState extends State<FinancialBarChart> {
  ChartFilter _selectedFilter = ChartFilter.sixMonths;
  int _selectedYear = DateTime.now().year;
  static const Color incomeColor = Color(0xFF00E676);
  static const Color expenseColor = Color(0xFFFF4081);
  static const double barWidth = 8.0;

  List<FinancialEntry> _filteredEntries = [];
  List<int> _availableYears = [];
  double _maxY = 1000;

  @override
  void initState() {
    super.initState();
    _calculateAvailableYears();
    _processData();
  }

  void _calculateAvailableYears() {
    if (widget.transactions.isEmpty) {
      _availableYears = [DateTime.now().year];
      return;
    }
    final years = widget.transactions.map((tx) => tx.date.year).toSet().toList();
    years.sort((a, b) => b.compareTo(a)); // Do mais novo para o mais antigo
    _availableYears = years;
    if (!_availableYears.contains(_selectedYear)) {
      _selectedYear = _availableYears.first;
    }
  }

  @override
  void didUpdateWidget(FinancialBarChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.transactions != widget.transactions) {
      _calculateAvailableYears();
      _processData();
    }
  }

  void _processData() {
    final now = DateTime.now();
    List<FinancialEntry> entries = [];

    switch (_selectedFilter) {
      case ChartFilter.month:
        // Agrupar por semanas do mês atual (Últimas 4 semanas)
        for (int i = 0; i < 4; i++) {
          final daysToSubtract = i * 7;
          final weekEnd = now.subtract(Duration(days: daysToSubtract));
          final weekStart = weekEnd.subtract(const Duration(days: 6));
          
          final weekTxs = widget.transactions.where((tx) =>
              tx.date.isAfter(weekStart.subtract(const Duration(seconds: 1))) &&
              tx.date.isBefore(weekEnd.add(const Duration(seconds: 1))));

          entries.add(FinancialEntry(
            date: weekStart,
            income: _sum(weekTxs, TransactionType.income),
            expense: _sum(weekTxs, TransactionType.expense),
          ));
        }
        entries = entries.reversed.toList();
        break;

      case ChartFilter.threeMonths:
      case ChartFilter.sixMonths:
      case ChartFilter.twelveMonths:
      case ChartFilter.max:
        int monthCount = 6;
        if (_selectedFilter == ChartFilter.threeMonths) monthCount = 3;
        if (_selectedFilter == ChartFilter.twelveMonths) monthCount = 12;
        if (_selectedFilter == ChartFilter.max) {
          if (widget.transactions.isEmpty) {
            monthCount = 6;
          } else {
            final firstDate = widget.transactions.fold(now, (prev, element) => 
              element.date.isBefore(prev) ? element.date : prev);
            monthCount = (now.year - firstDate.year) * 12 + now.month - firstDate.month + 1;
            if (monthCount < 1) monthCount = 1;
          }
        }

        for (int i = 0; i < monthCount; i++) {
          final monthDate = DateTime(now.year, now.month - i, 1);
          final monthTxs = widget.transactions.where((tx) =>
              tx.date.year == monthDate.year && tx.date.month == monthDate.month);

          entries.add(FinancialEntry(
            date: monthDate,
            income: _sum(monthTxs, TransactionType.income),
            expense: _sum(monthTxs, TransactionType.expense),
          ));
        }
        entries = entries.reversed.toList();
        break;

      case ChartFilter.year:
        // Agrupar por todos os meses do ano selecionado
        for (int i = 1; i <= 12; i++) {
          final monthDate = DateTime(_selectedYear, i, 1);
          final monthTxs = widget.transactions.where((tx) =>
              tx.date.year == monthDate.year && tx.date.month == monthDate.month);

          entries.add(FinancialEntry(
            date: monthDate,
            income: _sum(monthTxs, TransactionType.income),
            expense: _sum(monthTxs, TransactionType.expense),
          ));
        }
        break;
    }

    double maxVal = 0;
    for (var e in entries) {
      if (e.income > maxVal) maxVal = e.income;
      if (e.expense > maxVal) maxVal = e.expense;
    }

    setState(() {
      _filteredEntries = entries;
      _maxY = maxVal == 0 ? 1000 : maxVal * 1.2;
    });
  }

  double _sum(Iterable<TransactionModel> txs, TransactionType type) {
    return txs.where((tx) => tx.type == type).fold(0, (sum, tx) => sum + tx.value);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final textSecondary = isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;
    final textTertiary = isDark ? AppColors.textTertiaryDark : AppColors.textSecondaryLight.withValues(alpha: 0.6);
    final gridColor = isDark ? Colors.white.withValues(alpha: 0.05) : Colors.black.withValues(alpha: 0.05);
    final chipBg = isDark ? AppColors.surfaceDark : Colors.black.withValues(alpha: 0.05);

    return Column(
      children: [
        _buildFilterSelector(isDark, textSecondary, chipBg),
        const SizedBox(height: 20),
        _buildLegend(textSecondary),
        const SizedBox(height: 20),
        SizedBox(
          height: 200,
          child: Row(
            children: [
              _buildYAxis(textTertiary),
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    width: (_filteredEntries.length * 60.0).clamp(MediaQuery.of(context).size.width - 80, 2000),
                    child: BarChart(_mainBarData(isDark, textTertiary, gridColor)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFilterSelector(bool isDark, Color textSecondary, Color chipBg) {
    return SizedBox(
      width: double.infinity,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        // Adicionando padding interno para compensar o padding do pai e permitir scroll até a borda
        padding: const EdgeInsets.symmetric(horizontal: 4), 
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ...ChartFilter.values.map((filter) {
              if (filter == ChartFilter.year) return const SizedBox();
              
              final isSelected = _selectedFilter == filter;
              String label = "";
              switch (filter) {
                case ChartFilter.month: label = "Mês Atual"; break;
                case ChartFilter.threeMonths: label = "3 Meses"; break;
                case ChartFilter.sixMonths: label = "6 Meses"; break;
                case ChartFilter.twelveMonths: label = "1 ano"; break;
                case ChartFilter.max: label = "Máximo"; break;
                default: label = "";
              }

              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(
                    label,
                    style: GoogleFonts.inter(
                      color: isSelected ? Colors.black : textSecondary,
                      fontSize: 12,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                    softWrap: false,
                    overflow: TextOverflow.visible,
                  ),
                  selected: isSelected,
                  onSelected: (val) {
                    if (val) {
                      setState(() => _selectedFilter = filter);
                      _processData();
                    }
                  },
                  selectedColor: AppColors.primary,
                  backgroundColor: chipBg,
                  side: BorderSide(
                    color: isSelected ? AppColors.primary : (isDark ? Colors.white.withValues(alpha: 0.1) : Colors.black.withValues(alpha: 0.1)),
                  ),
                  showCheckmark: false,
                  // Aumentando paddings para garantir que o texto NUNCA seja cortado
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  labelPadding: const EdgeInsets.symmetric(horizontal: 4),
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              );
            }),
            // Filtro de Ano Especial - Refeito com Container para evitar bugs de clique do ChoiceChip
            PopupMenuButton<int>(
              offset: const Offset(0, 40),
              onSelected: (year) {
                setState(() {
                  _selectedYear = year;
                  _selectedFilter = ChartFilter.year;
                });
                _processData();
              },
              itemBuilder: (context) => _availableYears.map((year) {
                return PopupMenuItem<int>(
                  value: year,
                  child: Text(
                    year.toString(),
                    style: GoogleFonts.inter(fontSize: 14),
                  ),
                );
              }).toList(),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: _selectedFilter == ChartFilter.year ? AppColors.primary : chipBg,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: _selectedFilter == ChartFilter.year 
                        ? AppColors.primary 
                        : (isDark ? Colors.white.withValues(alpha: 0.1) : Colors.black.withValues(alpha: 0.1)),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _selectedFilter == ChartFilter.year ? _selectedYear.toString() : "Ano",
                      style: GoogleFonts.inter(
                        color: _selectedFilter == ChartFilter.year ? Colors.black : textSecondary,
                        fontSize: 12,
                        fontWeight: _selectedFilter == ChartFilter.year ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      Icons.keyboard_arrow_down,
                      size: 16,
                      color: _selectedFilter == ChartFilter.year ? Colors.black : textSecondary,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 16), // Espaço extra no final para o scroll
          ],
        ),
      ),
    );
  }

  Widget _buildYAxis(Color textTertiary) {
    return Container(
      width: 50,
      padding: const EdgeInsets.only(bottom: 22),
      child: BarChart(
        BarChartData(
          maxY: _maxY,
          titlesData: FlTitlesData(
            show: true,
            bottomTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 50,
                getTitlesWidget: (value, meta) {
                  if (value == 0) return const SizedBox();
                  return Text(
                    'R\$ ${value.toInt()}',
                    style: GoogleFonts.inter(color: textTertiary, fontSize: 9),
                  );
                },
              ),
            ),
          ),
          gridData: const FlGridData(show: false),
          borderData: FlBorderData(show: false),
          barGroups: [],
        ),
      ),
    );
  }

  BarChartData _mainBarData(bool isDark, Color textTertiary, Color gridColor) {
    return BarChartData(
      maxY: _maxY,
      alignment: BarChartAlignment.spaceAround,
      barTouchData: BarTouchData(
        touchTooltipData: BarTouchTooltipData(
          tooltipBgColor: isDark ? AppColors.surfaceDark : Colors.white,
          tooltipRoundedRadius: 8,
          getTooltipItem: (group, groupIndex, rod, rodIndex) {
            return BarTooltipItem(
              "${NumberFormat.simpleCurrency(locale: 'pt_BR').format(rod.toY)}\n",
              GoogleFonts.inter(
                color: rod.color, 
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            );
          },
        ),
      ),
      titlesData: FlTitlesData(
        show: true,
        leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            getTitlesWidget: (value, meta) {
              final index = value.toInt();
              if (index < 0 || index >= _filteredEntries.length) return const SizedBox();
              
              final date = _filteredEntries[index].date;
              String label = "";
              if (_selectedFilter == ChartFilter.month) {
                label = "Semana ${(index + 1)}";
              } else {
                label = DateFormat('MMM', 'pt_BR').format(date).toUpperCase();
              }

              return Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  label,
                  style: GoogleFonts.inter(color: textTertiary, fontSize: 10),
                ),
              );
            },
          ),
        ),
      ),
      gridData: FlGridData(
        show: true,
        drawVerticalLine: false,
        getDrawingHorizontalLine: (value) => FlLine(
          color: gridColor,
          strokeWidth: 1,
          dashArray: [5, 5],
        ),
      ),
      borderData: FlBorderData(show: false),
      barGroups: List.generate(_filteredEntries.length, (i) {
        final entry = _filteredEntries[i];
        return BarChartGroupData(
          x: i,
          barsSpace: 4,
          barRods: [
            BarChartRodData(
              toY: entry.income,
              color: incomeColor,
              width: barWidth,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
            ),
            BarChartRodData(
              toY: entry.expense,
              color: expenseColor,
              width: barWidth,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildLegend(Color textSecondary) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        _legendItem("Receita", incomeColor, textSecondary),
        const SizedBox(width: 16),
        _legendItem("Despesa", expenseColor, textSecondary),
      ],
    );
  }

  Widget _legendItem(String label, Color color, Color textSecondary) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: GoogleFonts.inter(color: textSecondary, fontSize: 11),
        ),
      ],
    );
  }
}
