import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/app_card.dart';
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
          _buildInsightsHeader(onSurface, onSurfaceVariant),
          const SizedBox(height: 10),
          Container(height: 1, color: theme.dividerColor),
          const SizedBox(height: 10),
          _buildInsightCard(context),
          const SizedBox(height: 25),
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

  Widget _buildInsightsHeader(Color onSurface, Color onSurfaceVariant) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            const Icon(Icons.auto_awesome, color: AppColors.primary),
            const SizedBox(width: 8),
            Text(
              "Insights da IA",
              style: TextStyle(color: onSurface, fontWeight: FontWeight.w600),
            ),
          ],
        ),
        Text("Ver mais", style: TextStyle(color: onSurfaceVariant)),
      ],
    );
  }

  Widget _buildInsightCard(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      color: theme.colorScheme.surface,
      border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
      child: Row(
        children: [
          const Icon(Icons.auto_awesome, color: AppColors.primary, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              "Você gastou menos este mês 🎉",
              style: TextStyle(color: theme.colorScheme.onSurface),
            ),
          ),
        ],
      ),
    );
  }
}
