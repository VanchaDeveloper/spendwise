import 'package:flutter/material.dart';
import 'package:spendwise/core/constants/app_colors.dart';
import 'package:spendwise/core/utils/currency_formatter.dart';

class BudgetProgressBar extends StatelessWidget {
  const BudgetProgressBar({super.key, required this.spent, required this.limit});

  final double spent;
  final double limit;

  @override
  Widget build(BuildContext context) {
    final rawPercent = limit <= 0 ? 0.0 : spent / limit;
    final percent = rawPercent < 0 ? 0.0 : (rawPercent > 1 ? 1.0 : rawPercent);
    final isOver = limit > 0 && spent > limit;
    final color = isOver
        ? AppColors.red
        : percent >= 0.8
            ? const Color(0xFFE8C15B)
            : AppColors.green;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Monthly budget', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
              Text(
                '${CurrencyFormatter.format(spent)} / ${CurrencyFormatter.format(limit)}',
                style: const TextStyle(fontSize: 12.5, color: AppColors.textFaint),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: percent,
              minHeight: 8,
              backgroundColor: AppColors.background,
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
        ],
      ),
    );
  }
}
