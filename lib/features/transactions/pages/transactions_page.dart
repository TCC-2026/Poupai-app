import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/transaction_tile.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/constants/app_categories.dart';
import '../models/transaction_model.dart';
import '../repositories/transaction_repository.dart';
import '../services/transaction_export_service.dart';
import '../utils/transaction_filter_utils.dart';
import 'add_transaction_page.dart';

class TransactionsPage extends StatefulWidget {
  const TransactionsPage({super.key});

  @override
  State<TransactionsPage> createState() => TransactionsPageState();
}

class TransactionsPageState extends State<TransactionsPage> {
  final _repository = TransactionRepository();

  // Criado uma vez só: chamar getCombinedTransactions() dentro do build abria
  // uma assinatura nova a cada setState, o StreamBuilder voltava a "carregando"
  // e a tela era remontada — a rolagem dos chips voltava para o início.
  late final Stream<List<TransactionModel>> _transactionsStream =
      _repository.getCombinedTransactions();

  bool _isSearching = false;
  String _searchQuery = '';
  final _searchController = TextEditingController();

  String? _selectedMonth;
  TransactionTypeFilter _typeFilter = TransactionTypeFilter.all;
  Set<String> _selectedCategories = {};

  bool _swipeHintShown = true;

  // Últimos dados exibidos, guardados para a exportação (RF012).
  final _exportService = TransactionExportService();
  List<TransactionModel> _lastAll = [];
  List<TransactionModel> _lastFiltered = [];
  String _lastMonth = '';
  bool _isExporting = false;

  void showSwipeHint() {
    if (mounted) setState(() => _swipeHintShown = false);
  }

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<String> _extractMonths(List<TransactionModel> transactions) {
    final months = transactions
        .map((t) => monthKeyOf(t.date))
        .toSet()
        .toList();
    months.sort((a, b) => b.compareTo(a));
    return months;
  }

  String _monthLabel(String ym) {
    const names = [
      'Jan', 'Fev', 'Mar', 'Abr', 'Mai', 'Jun',
      'Jul', 'Ago', 'Set', 'Out', 'Nov', 'Dez'
    ];
    final parts = ym.split('-');
    return '${names[int.parse(parts[1]) - 1]} ${parts[0]}';
  }

  List<TransactionModel> _applyFilters(
      List<TransactionModel> all, String effectiveMonth) {
    return filterTransactions(
      all,
      month: effectiveMonth,
      query: _searchQuery,
      type: _typeFilter,
      categories: _selectedCategories,
    );
  }

  void _onTypeTap(TransactionTypeFilter type) {
    setState(() {
      _typeFilter = type;
      _selectedCategories = keepCategoriesForType(_selectedCategories, type);
    });
  }

  void _onCategoryTap(String category) {
    setState(() {
      if (!_selectedCategories.remove(category)) {
        _selectedCategories.add(category);
      }
    });
  }

  Future<void> _confirmDelete(
      BuildContext context, TransactionModel tx) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Excluir transação'),
        content:
            const Text('Tem certeza? Esta ação não pode ser desfeita.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.negative,
            ),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await _repository.deleteTransaction(tx.id);
        if (!mounted) return;
      } catch (e) {
        if (!mounted) return;
        // ignore: use_build_context_synchronously
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Erro ao excluir. Tente novamente.')),
        );
      }
    }
  }

  Future<void> _showExportOptions(BuildContext context) async {
    if (_isExporting) return;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Estado local do modal (convenção do projeto para StatefulBuilder).
    var format = ExportFormat.xlsx;

    final choice =
        await showModalBottomSheet<({bool onlyMonth, ExportFormat format})>(
      context: context,
      backgroundColor: isDark ? AppColors.modalSurfaceDark : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          Widget formatChip(ExportFormat value, String label) {
            final selected = format == value;
            return ChoiceChip(
              label: Text(label),
              selected: selected,
              onSelected: (_) => setModalState(() => format = value),
              selectedColor: AppColors.primary.withValues(alpha: 0.2),
              backgroundColor:
                  isDark ? AppColors.cardDark : AppColors.surfaceLight,
              labelStyle: TextStyle(
                color: selected
                    ? AppColors.primary
                    : (isDark ? Colors.white60 : Colors.black54),
                fontWeight: selected ? FontWeight.bold : FontWeight.normal,
              ),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20)),
              side: BorderSide(
                  color: selected ? AppColors.primary : Colors.transparent),
            );
          }

          return SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
                  child: Text(
                    'Exportar extrato',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(ctx).colorScheme.onSurface,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Wrap(
                    spacing: 8,
                    children: [
                      formatChip(ExportFormat.xlsx, 'Excel (.xlsx)'),
                      formatChip(ExportFormat.csv, 'CSV'),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                ListTile(
                  leading: Icon(Icons.calendar_month_outlined,
                      color: AppColors.primary),
                  title: const Text('Mês exibido (com os filtros)'),
                  subtitle: _lastMonth.isEmpty
                      ? null
                      : Text(_monthLabel(_lastMonth)),
                  onTap: () =>
                      Navigator.pop(ctx, (onlyMonth: true, format: format)),
                ),
                ListTile(
                  leading: Icon(Icons.history, color: AppColors.primary),
                  title: const Text('Todo o histórico'),
                  onTap: () =>
                      Navigator.pop(ctx, (onlyMonth: false, format: format)),
                ),
                const SizedBox(height: 8),
              ],
            ),
          );
        },
      ),
    );
    if (choice == null || !context.mounted) return;
    final onlyMonth = choice.onlyMonth;

    final transactions = onlyMonth ? _lastFiltered : _lastAll;
    final messenger = ScaffoldMessenger.of(context);
    if (transactions.isEmpty) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Nenhum lançamento para exportar.')),
      );
      return;
    }

    setState(() => _isExporting = true);
    try {
      await _exportService.share(
        transactions,
        format: choice.format,
        baseName: onlyMonth
            ? 'poupai_extrato_$_lastMonth'
            : 'poupai_extrato_completo',
      );
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Não foi possível exportar o extrato.')),
      );
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  Widget _circleIcon(IconData icon, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardDark : AppColors.surfaceLight,
        shape: BoxShape.circle,
      ),
      child: Icon(icon,
          color: isDark ? Colors.white70 : Colors.black54, size: 20),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
        title: _isSearching
            ? TextField(
                controller: _searchController,
                autofocus: true,
                style: TextStyle(color: theme.colorScheme.onSurface),
                decoration: InputDecoration(
                  hintText: 'Buscar por título...',
                  hintStyle: TextStyle(
                    color: isDark ? Colors.white38 : Colors.black38,
                  ),
                  border: InputBorder.none,
                ),
                onChanged: (value) =>
                    setState(() => _searchQuery = value.toLowerCase()),
              )
            : Text(
                'Extratos',
                style: TextStyle(
                  color: theme.colorScheme.onSurface,
                  fontWeight: FontWeight.bold,
                  fontSize: 24,
                ),
              ),
        actions: [
          if (_isSearching)
            IconButton(
              icon: Icon(Icons.close,
                  color: isDark ? Colors.white70 : Colors.black54),
              onPressed: () => setState(() {
                _isSearching = false;
                _searchQuery = '';
                _searchController.clear();
              }),
            )
          else ...[
            IconButton(
              tooltip: 'Exportar extrato',
              icon: _isExporting
                  ? const SizedBox(
                      width: 36,
                      height: 36,
                      child: Padding(
                        padding: EdgeInsets.all(8),
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    )
                  : _circleIcon(Icons.file_download_outlined, isDark),
              onPressed:
                  _isExporting ? null : () => _showExportOptions(context),
            ),
            IconButton(
              icon: _circleIcon(Icons.search, isDark),
              onPressed: () => setState(() => _isSearching = true),
            ),
          ],
          const SizedBox(width: 10),
        ],
      ),
      body: StreamBuilder<List<TransactionModel>>(
        stream: _transactionsStream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting &&
              !snapshot.hasData) {
            return Center(
                child: CircularProgressIndicator(color: AppColors.primary));
          }

          final allTransactions = snapshot.data ?? [];
          final months = _extractMonths(allTransactions);
          final effectiveMonth =
              (_selectedMonth != null && months.contains(_selectedMonth))
                  ? _selectedMonth!
                  : (months.isNotEmpty ? months.first : '');

          final filtered = effectiveMonth.isEmpty
              ? <TransactionModel>[]
              : _applyFilters(allTransactions, effectiveMonth);

          // Guardados para a exportação; não precisam de setState.
          _lastAll = allTransactions;
          _lastFiltered = filtered;
          _lastMonth = effectiveMonth;

          double totalIncome = 0;
          double totalExpense = 0;
          for (var t in filtered) {
            if (t.type == TransactionType.income) {
              totalIncome += t.value;
            } else {
              totalExpense += t.value;
            }
          }

          return Column(
            children: [
              _monthSelector(context, months, effectiveMonth, isDark),
              _filterPills(context, isDark),
              Expanded(
                child: CustomScrollView(
                  slivers: [
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 20),
                        child: Row(
                          children: [
                            Expanded(
                              child: _summaryCard(context, 'Entradas',
                                  totalIncome, AppColors.positive,
                                  Icons.trending_up),
                            ),
                            const SizedBox(width: 15),
                            Expanded(
                              child: _summaryCard(context, 'Saídas',
                                  totalExpense, AppColors.negative,
                                  Icons.trending_down),
                            ),
                          ],
                        ),
                      ),
                    ),
                    ..._buildGroupedList(context, filtered),
                    const SliverToBoxAdapter(child: SizedBox(height: 100)),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _monthSelector(BuildContext context, List<String> months,
      String effectiveMonth, bool isDark) {
    if (months.isEmpty) return const SizedBox.shrink();
    // Setinhas no lugar da faixa com rolagem; andam só entre os meses com
    // lançamentos (os mesmos que a faixa mostrava), sem mês vazio.
    final older = adjacentMonth(months, effectiveMonth, older: true);
    final newer = adjacentMonth(months, effectiveMonth, older: false);
    final iconColor = isDark ? Colors.white70 : Colors.black54;
    final disabledColor = isDark ? Colors.white24 : Colors.black26;

    return Container(
      height: 50,
      margin: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardDark : AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.chevron_left),
            color: iconColor,
            disabledColor: disabledColor,
            tooltip: 'Mês anterior',
            onPressed: older == null
                ? null
                : () => setState(() => _selectedMonth = older),
          ),
          Expanded(
            child: Text(
              monthLabelLong(effectiveMonth),
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurface,
                fontWeight: FontWeight.bold,
                fontSize: 15,
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.chevron_right),
            color: iconColor,
            disabledColor: disabledColor,
            tooltip: 'Próximo mês',
            onPressed: newer == null
                ? null
                : () => setState(() => _selectedMonth = newer),
          ),
        ],
      ),
    );
  }

  /// Abas fixas de tipo (cabem na largura, sem rolagem) + chips das categorias
  /// do tipo escolhido.
  Widget _filterPills(BuildContext context, bool isDark) {
    final categories = ['Todas', ...categoriesForTypeFilter(_typeFilter)];
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 15, 20, 0),
          child: _typeSegmentedControl(isDark),
        ),
        SizedBox(
          height: 52,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(20, 6, 20, 0),
            itemCount: categories.length,
            itemBuilder: (context, index) {
              final category = categories[index];
              final isAll = category == 'Todas';
              final isSelected = isAll
                  ? _selectedCategories.isEmpty
                  : _selectedCategories.contains(category);
              return Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: _categoryChip(
                  label: category,
                  isSelected: isSelected,
                  isDark: isDark,
                  onSelected: () => isAll
                      ? setState(() => _selectedCategories = {})
                      : _onCategoryTap(category),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _typeSegmentedControl(bool isDark) {
    Widget segment(TransactionTypeFilter type, String label) {
      final selected = _typeFilter == type;
      return Expanded(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => _onTypeTap(type),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.symmetric(vertical: 9),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: selected
                  ? AppColors.primary.withValues(alpha: 0.2)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(30),
              border: Border.all(
                color: selected ? AppColors.primary : Colors.transparent,
              ),
            ),
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                color: selected
                    ? AppColors.primary
                    : (isDark ? Colors.white60 : Colors.black54),
                fontWeight: selected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardDark : AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        children: [
          segment(TransactionTypeFilter.all, 'Todos'),
          segment(TransactionTypeFilter.income, 'Receitas'),
          segment(TransactionTypeFilter.expense, 'Despesas'),
        ],
      ),
    );
  }

  Widget _categoryChip({
    required String label,
    required bool isSelected,
    required bool isDark,
    required VoidCallback onSelected,
  }) {
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => onSelected(),
      selectedColor: AppColors.primary.withValues(alpha: 0.2),
      backgroundColor: isDark ? AppColors.cardDark : AppColors.surfaceLight,
      labelStyle: TextStyle(
        color: isSelected
            ? AppColors.primary
            : (isDark ? Colors.white60 : Colors.black54),
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      side: BorderSide(
          color: isSelected ? AppColors.primary : Colors.transparent),
    );
  }

  Widget _summaryCard(BuildContext context, String label, double value,
      Color color, IconData icon) {
    return AppCard(
      padding: const EdgeInsets.all(16),
      color: color.withValues(alpha: 0.05),
      border: Border.all(color: color.withValues(alpha: 0.1)),
      borderRadius: 16,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 14),
              const SizedBox(width: 5),
              Text(label,
                  style: TextStyle(
                      color: color.withValues(alpha: 0.7), fontSize: 12)),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            CurrencyFormatter.format(value),
            style: TextStyle(
                color: color, fontWeight: FontWeight.bold, fontSize: 16),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildGroupedList(
      BuildContext context, List<TransactionModel> transactions) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    if (transactions.isEmpty) {
      return [
        SliverFillRemaining(
          child: Center(
            child: Text(
              'Nenhuma transação',
              style: TextStyle(
                  color: isDark ? Colors.white38 : Colors.black38),
            ),
          ),
        ),
      ];
    }

    final groups = <String, List<TransactionModel>>{};
    for (var tx in transactions) {
      final dateStr =
          '${tx.date.day.toString().padLeft(2, '0')} DE ${_getMonthName(tx.date.month)}';
      groups.putIfAbsent(dateStr, () => []).add(tx);
    }

    bool isFirst = true;
    final slivers = <Widget>[];
    groups.forEach((date, txs) {
      slivers.add(
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
            child: Text(
              date,
              style: TextStyle(
                color: isDark
                    ? AppColors.textTertiaryDark
                    : AppColors.textSecondaryLight,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ),
        ),
      );

      final List<Widget> tiles = [];
      for (var i = 0; i < txs.length; i++) {
        final tx = txs[i];
        final shouldPeek = isFirst && i == 0 && !_swipeHintShown;
        tiles.add(TransactionTile(
          key: ValueKey(tx.id),
          transaction: tx,
          peek: shouldPeek,
          onTap: () => _showTransactionDetail(context, tx),
          onEdit: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => AddTransactionPage(transaction: tx),
            ),
          ),
          onDelete: () => _confirmDelete(context, tx),
        ));
      }
      if (isFirst && tiles.isNotEmpty) isFirst = false;

      slivers.add(
        SliverList(
          delegate: SliverChildListDelegate(tiles),
        ),
      );
    });

    return slivers;
  }

  String _getMonthName(int month) {
    const months = [
      'JAN.', 'FEV.', 'MAR.', 'ABR.', 'MAI.', 'JUN.',
      'JUL.', 'AGO.', 'SET.', 'OUT.', 'NOV.', 'DEZ.'
    ];
    return months[month - 1];
  }

  String _formatDate(DateTime date) {
    const months = [
      'jan.', 'fev.', 'mar.', 'abr.', 'mai.', 'jun.',
      'jul.', 'ago.', 'set.', 'out.', 'nov.', 'dez.'
    ];
    return '${date.day.toString().padLeft(2, '0')} ${months[date.month - 1]} ${date.year}';
  }

  Widget _infoCard(String label, String value, bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
      decoration: BoxDecoration(
        color: isDark ? AppColors.modalCardDark : Colors.black.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: TextStyle(
              fontSize: 10,
              color: isDark ? Colors.white38 : Colors.black38,
              letterSpacing: 0.4,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 13,
              color: isDark ? Colors.white70 : Colors.black87,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _descriptionCard(String description, bool isDark) {
    final hasDesc = description.isNotEmpty;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
      decoration: BoxDecoration(
        color: isDark ? AppColors.modalCardDark : Colors.black.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'DESCRIÇÃO',
            style: TextStyle(
              fontSize: 10,
              color: isDark ? Colors.white38 : Colors.black38,
              letterSpacing: 0.4,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            hasDesc ? description : 'Sem descrição',
            style: TextStyle(
              fontSize: 13,
              height: 1.4,
              color: hasDesc
                  ? (isDark ? Colors.white54 : Colors.black54)
                  : (isDark ? Colors.white24 : Colors.black26),
            ),
          ),
        ],
      ),
    );
  }

  void _showTransactionDetail(BuildContext context, TransactionModel tx) {
    final isIncome = tx.type == TransactionType.income;
    final color = isIncome ? AppColors.positive : AppColors.negative;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        decoration: BoxDecoration(
          color: isDark ? AppColors.modalSurfaceDark : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header colorido
            Container(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.18),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: Column(
                children: [
                  Center(
                    child: Container(
                      width: 36,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.4),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.25),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Icon(
                          AppCategories.allCategories[tx.category] ?? Icons.category,
                          color: color,
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              tx.title.isNotEmpty ? tx.title : tx.category,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: isDark ? Colors.white : AppColors.textPrimaryLight,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 5),
                            Text(
                              '${isIncome ? '+ ' : '- '}${CurrencyFormatter.format(tx.value)}',
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                color: color,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            // Body
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(child: _infoCard('Data', _formatDate(tx.date), isDark)),
                      const SizedBox(width: 8),
                      Expanded(child: _infoCard('Categoria', tx.category, isDark)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _descriptionCard(tx.description, isDark),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(context),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            side: BorderSide(color: isDark ? Colors.white12 : Colors.black12),
                            foregroundColor: isDark ? Colors.white54 : Colors.black54,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                          child: const Text(
                            'Fechar',
                            style: TextStyle(fontSize: 14),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        flex: 2,
                        child: ElevatedButton.icon(
                          onPressed: () {
                            final nav = Navigator.of(context);
                            nav.pop();
                            nav.push(MaterialPageRoute(
                              builder: (_) => AddTransactionPage(transaction: tx),
                            ));
                          },
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            backgroundColor: color,
                            foregroundColor: Colors.black,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                          icon: const Icon(Icons.edit_outlined, size: 18),
                          label: const Text(
                            'Editar',
                            style: TextStyle(
                                fontSize: 14, fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
