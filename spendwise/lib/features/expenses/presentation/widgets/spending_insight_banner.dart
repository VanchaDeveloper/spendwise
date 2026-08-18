import 'package:flutter/material.dart';
import 'package:spendwise/core/constants/app_colors.dart';
import 'package:spendwise/features/expenses/domain/entities/spending_insight.dart';

class SpendingInsightBanner extends StatelessWidget {
  const SpendingInsightBanner({super.key, required this.insight});

  final SpendingInsight insight;

  @override
  Widget build(BuildContext context) {
    final color = switch (insight.trend) {
      InsightTrend.up => AppColors.red,
      InsightTrend.down => AppColors.green,
      InsightTrend.neutral => AppColors.cyan,
      InsightTrend.insufficientData => AppColors.textFaint,
    };
    final icon = switch (insight.trend) {
      InsightTrend.up => Icons.trending_up_rounded,
      InsightTrend.down => Icons.trending_down_rounded,
      InsightTrend.neutral => Icons.trending_flat_rounded,
      InsightTrend.insufficientData => Icons.insights_rounded,
    };

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(insight.message, style: const TextStyle(fontSize: 13, height: 1.35)),
          ),
        ],
      ),
    );
  }
}
