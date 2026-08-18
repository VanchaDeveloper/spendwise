import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:spendwise/core/constants/app_colors.dart';
import 'package:spendwise/core/utils/currency_formatter.dart';
import 'package:spendwise/features/expenses/domain/entities/expense_category.dart';
import 'package:spendwise/features/expenses/domain/entities/expense_summary.dart';
import 'package:spendwise/features/expenses/presentation/widgets/category_icon.dart';

class CategoryPieChart extends StatelessWidget {
  const CategoryPieChart({super.key, required this.summary});

  final ExpenseSummary summary;

  @override
  Widget build(BuildContext context) {
    if (summary.total == 0) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 40),
        child: Center(
          child: Text('No spending to chart yet', style: TextStyle(color: AppColors.textFaint)),
        ),
      );
    }

    final entries = summary.byCategory.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Column(
      children: [
        SizedBox(
          height: 200,
          child: PieChart(
            PieChartData(
              sectionsSpace: 3,
              centerSpaceRadius: 52,
              sections: [
                for (final entry in entries)
                  PieChartSectionData(
                    value: entry.value,
                    color: entry.key.color,
                    radius: 42,
                    showTitle: false,
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        for (final entry in entries)
          _LegendRow(category: entry.key, amount: entry.value, summary: summary),
      ],
    );
  }
}

class _LegendRow extends StatelessWidget {
  const _LegendRow({required this.category, required this.amount, required this.summary});

  final ExpenseCategory category;
  final double amount;
  final ExpenseSummary summary;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: category.color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 10),
          Expanded(child: Text(category.label, style: const TextStyle(fontSize: 13.5))),
          Text(
            CurrencyFormatter.format(amount),
            style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
          ),
          const SizedBox(width: 10),
          SizedBox(
            width: 42,
            child: Text(
              '${summary.percentageOf(category).toStringAsFixed(0)}%',
              textAlign: TextAlign.right,
              style: const TextStyle(fontSize: 12.5, color: AppColors.textFaint),
            ),
          ),
        ],
      ),
    );
  }
}
