import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/transaction_tile.dart';
import '../../transactions/models/transaction_model.dart';
import 'financial_bar_chart.dart';

class RecentTransactionsSection extends StatelessWidget {
  final List<TransactionModel> transactions;
  final List<TransactionModel> allTransactions;

  const RecentTransactionsSection({
    super.key, 
    required this.transactions,
    required this.allTransactions,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final onSurface = theme.colorScheme.onSurface;
    final onSurfaceVariant = theme.colorScheme.onSurfaceVariant;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.bar_chart, color: AppColors.primary, size: 20),
              const SizedBox(width: 8),
              Text(
                "Receitas vs Despesas",
                style: TextStyle(color: onSurface, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 15),
          FinancialBarChart(transactions: allTransactions),
          const SizedBox(height: 25),
          Row(
            children: [
              const Icon(Icons.history, color: AppColors.primary, size: 20),
              const SizedBox(width: 8),
              Text(
                "Últimas Transações",
                style: TextStyle(color: onSurface, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (transactions.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Text(
                  "Nenhuma transação recente",
                  style: TextStyle(color: onSurfaceVariant),
                ),
              ),
            ),
          ...transactions.map((tx) => TransactionTile(transaction: tx, isCompact: true)),
          const SizedBox(height: 80),
        ],
      ),
    );
  }

}
