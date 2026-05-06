import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import 'app_card.dart';
import '../../features/transactions/models/transaction_model.dart';
import '../utils/currency_formatter.dart';
import '../constants/app_categories.dart';

class TransactionTile extends StatelessWidget {
  final TransactionModel transaction;
  final bool isCompact;

  const TransactionTile({
    super.key,
    required this.transaction,
    this.isCompact = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isIncome = transaction.type == TransactionType.income;
    final color = isIncome ? AppColors.positive : AppColors.negative;

    if (isCompact) {
      return AppCard(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        color: theme.colorScheme.surface,
        child: Row(
          children: [
            Icon(
              AppCategories.allCategories[transaction.category] ?? Icons.category,
              color: color,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                transaction.titulo.isNotEmpty ? transaction.titulo : transaction.category,
                style: TextStyle(color: theme.colorScheme.onSurface),
              ),
            ),
            Text(
              "${isIncome ? '+' : '-'} ${CurrencyFormatter.format(transaction.value)}",
              style: TextStyle(color: color),
            ),
          ],
        ),
      );
    }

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
              AppCategories.allCategories[transaction.category] ?? Icons.category,
              color: isDark ? Colors.orangeAccent : Colors.deepOrange,
              size: 24,
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  transaction.titulo.isNotEmpty ? transaction.titulo : transaction.category,
                  style: TextStyle(
                    color: theme.colorScheme.onSurface,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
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
                    transaction.category,
                    style: TextStyle(
                      color: isDark ? Colors.white38 : Colors.black38,
                      fontSize: 10,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Text(
            "${isIncome ? '+' : '-'} ${CurrencyFormatter.format(transaction.value)}",
            style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 16),
          ),
        ],
      ),
    );
  }
}
