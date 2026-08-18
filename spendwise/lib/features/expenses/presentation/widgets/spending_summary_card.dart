import 'package:flutter/material.dart';
import 'package:spendwise/core/constants/app_colors.dart';
import 'package:spendwise/core/utils/currency_formatter.dart';
import 'package:spendwise/core/utils/date_formatter.dart';
import 'package:spendwise/features/expenses/domain/entities/expense_summary.dart';

class SpendingSummaryCard extends StatelessWidget {
  const SpendingSummaryCard({super.key, required this.summary, required this.month});

  final ExpenseSummary summary;
  final DateTime month;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            DateFormatter.monthLabel(month).toUpperCase(),
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 12,
              letterSpacing: 0.6,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            CurrencyFormatter.format(summary.total),
            style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          Text(
            '${summary.transactionCount} transaction${summary.transactionCount == 1 ? '' : 's'}',
            style: const TextStyle(color: Colors.white70, fontSize: 13),
          ),
        ],
      ),
    );
  }
}
