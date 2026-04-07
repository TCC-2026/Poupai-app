import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/app_card.dart';
import '../models/transaction_model.dart';
import '../repositories/transaction_repository.dart';
import 'add_transaction_page.dart';

class TransactionsPage extends StatefulWidget {
  const TransactionsPage({super.key});

  @override
  State<TransactionsPage> createState() => _TransactionsPageState();
}

class _TransactionsPageState extends State<TransactionsPage> {
  final _repository = TransactionRepository();
  String _activeFilter = 'Todos';

  final List<String> _filters = ['Todos', 'Receitas', 'Despesas', 'Alimentação', 'Transporte'];

  final Map<String, IconData> _categoryIcons = {
    'Alimentação': Icons.fastfood,
    'Transporte': Icons.directions_car,
    'Moradia': Icons.home,
    'Saúde': Icons.medical_services,
    'Lazer': Icons.videogame_asset,
    'Educação': Icons.menu_book,
    'Assinaturas': Icons.apps,
    'Vestuário': Icons.checkroom,
    'Viagem': Icons.flight,
    'Investimentos': Icons.trending_up,
    'Outros': Icons.add,
    'Receita': Icons.attach_money,
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          'Extratos', 
          style: TextStyle(
            color: theme.colorScheme.onSurface, 
            fontWeight: FontWeight.bold, 
            fontSize: 24
          )
        ),
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
        actions: [
          IconButton(
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: isDark ? AppColors.cardDark : AppColors.surfaceLight, 
                shape: BoxShape.circle
              ),
              child: Icon(
                Icons.search, 
                color: isDark ? Colors.white70 : Colors.black54, 
                size: 20
              ),
            ),
            onPressed: () {},
          ),
          const SizedBox(width: 10),
        ],
      ),
      body: Column(
        children: [
          /// MONTH SELECTOR
          _monthSelector(context),

          /// FILTERS
          _filterPills(context),

          Expanded(
            child: StreamBuilder<List<TransactionModel>>(
              stream: _repository.getCombinedTransactions(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(child: CircularProgressIndicator(color: AppColors.primary));
                }

                var transactions = snapshot.data ?? [];

                // Apply simple filtering
                if (_activeFilter == 'Receitas') {
                  transactions = transactions.where((t) => t.type == TransactionType.income).toList();
                } else if (_activeFilter == 'Despesas') {
                  transactions = transactions.where((t) => t.type == TransactionType.expense).toList();
                } else if (_activeFilter != 'Todos') {
                  transactions = transactions.where((t) => t.category == _activeFilter).toList();
                }

                double totalIncome = 0;
                double totalExpense = 0;
                for (var t in transactions) {
                  if (t.type == TransactionType.income) {
                    totalIncome += t.value;
                  } else {
                    totalExpense += t.value;
                  }
                }

                return CustomScrollView(
                  slivers: [
                    /// SUMMARY CARDS
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                        child: Row(
                          children: [
                            Expanded(child: _summaryCard(context, 'Entradas', totalIncome, AppColors.positive, Icons.trending_up)),
                            const SizedBox(width: 15),
                            Expanded(child: _summaryCard(context, 'Saídas', totalExpense, AppColors.negative, Icons.trending_down)),
                          ],
                        ),
                      ),
                    ),

                    /// TRANSACTION LIST GROUPED BY DATE
                    ..._buildGroupedList(context, transactions),
                    
                    const SliverToBoxAdapter(child: SizedBox(height: 100)),
                  ],
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddTransactionPage()),
          );
        },
        child: const Icon(Icons.add, color: Colors.black, size: 30),
      ),
    );
  }

  Widget _monthSelector(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final months = ['Fev 2026', 'Jan 2026', 'Dez 2025', 'Nov 2025'];
    return SizedBox(
      height: 50,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: months.length,
        itemBuilder: (context, index) {
          final isSelected = index == 0;
          return Container(
            margin: const EdgeInsets.only(right: 10),
            padding: const EdgeInsets.symmetric(horizontal: 20),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: isSelected ? AppColors.primary : (isDark ? AppColors.cardDark : AppColors.surfaceLight),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              months[index],
              style: TextStyle(
                color: isSelected ? Colors.black : (isDark ? Colors.white60 : Colors.black54),
                fontWeight: FontWeight.bold,
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _filterPills(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Container(
      height: 60,
      margin: const EdgeInsets.only(top: 15),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: _filters.length,
        itemBuilder: (context, index) {
          final filter = _filters[index];
          final isSelected = _activeFilter == filter;
          return Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: ChoiceChip(
              label: Text(filter),
              selected: isSelected,
              onSelected: (val) => setState(() => _activeFilter = filter),
              selectedColor: AppColors.primary.withValues(alpha: 0.2),
              backgroundColor: isDark ? AppColors.cardDark : AppColors.surfaceLight,
              labelStyle: TextStyle(
                color: isSelected ? AppColors.primary : (isDark ? Colors.white60 : Colors.black54),
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              side: BorderSide(color: isSelected ? AppColors.primary : Colors.transparent),
            ),
          );
        },
      ),
    );
  }

  Widget _summaryCard(BuildContext context, String label, double value, Color color, IconData icon) {
    final theme = Theme.of(context);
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
              Text(label, style: TextStyle(color: color.withValues(alpha: 0.7), fontSize: 12)),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            "R\$ ${value.toStringAsFixed(2)}",
            style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 16),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildGroupedList(BuildContext context, List<TransactionModel> transactions) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    if (transactions.isEmpty) {
      return [
        SliverFillRemaining(
          child: Center(
            child: Text(
              'Nenhuma transação', 
              style: TextStyle(color: isDark ? Colors.white38 : Colors.black38)
            )
          ),
        )
      ];
    }

    final groups = <String, List<TransactionModel>>{};
    for (var tx in transactions) {
      final dateStr = "${tx.date.day.toString().padLeft(2, '0')} DE ${_getMonthName(tx.date.month)}";
      groups.putIfAbsent(dateStr, () => []).add(tx);
    }

    final slivers = <Widget>[];
    groups.forEach((date, txs) {
      slivers.add(
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
            child: Text(
              date,
              style: TextStyle(
                color: isDark ? AppColors.textTertiaryDark : AppColors.textSecondaryLight, 
                fontWeight: FontWeight.bold, 
                fontSize: 12
              ),
            ),
          ),
        ),
      );

      slivers.add(
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final tx = txs[index];
                final isIncome = tx.type == TransactionType.income;
                final color = isIncome ? AppColors.positive : AppColors.negative;

                return AppCard(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(12),
                  borderRadius: 16,
                  color: theme.colorScheme.surface,
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: theme.scaffoldBackgroundColor,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          _categoryIcons[tx.category] ?? Icons.category, 
                          color: isDark ? Colors.orangeAccent : Colors.deepOrange, 
                          size: 24
                        ),
                      ),
                      const SizedBox(width: 15),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              tx.description.isNotEmpty ? tx.description : tx.category,
                              style: TextStyle(
                                color: theme.colorScheme.onSurface, 
                                fontWeight: FontWeight.bold, 
                                fontSize: 16
                              ),
                            ),
                            const SizedBox(height: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: theme.scaffoldBackgroundColor,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                tx.category,
                                style: TextStyle(
                                  color: isDark ? Colors.white38 : Colors.black38, 
                                  fontSize: 10
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        "${isIncome ? '+' : '-'} R\$ ${tx.value.toStringAsFixed(2)}",
                        style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                    ],
                  ),
                );
              },
              childCount: txs.length,
            ),
          ),
        ),
      );
    });

    return slivers;
  }

  String _getMonthName(int month) {
    const months = ['JAN.', 'FEV.', 'MAR.', 'ABR.', 'MAI.', 'JUN.', 'JUL.', 'AGO.', 'SET.', 'OUT.', 'NOV.', 'DEZ.'];
    return months[month - 1];
  }
}
