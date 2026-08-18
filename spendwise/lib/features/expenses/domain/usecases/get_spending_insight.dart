import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:spendwise/core/error/failures.dart';
import 'package:spendwise/core/usecase/usecase.dart';
import 'package:spendwise/features/expenses/domain/entities/expense.dart';
import 'package:spendwise/features/expenses/domain/entities/expense_category.dart';
import 'package:spendwise/features/expenses/domain/entities/spending_insight.dart';
import 'package:spendwise/features/expenses/domain/repositories/expense_repository.dart';

/// Compares this month's spending against the trailing [_lookbackMonths]
/// average, overall and per category, and produces a single human-readable
/// headline.
///
/// A category-level swing is surfaced first (it's more actionable than
/// "you spent more overall"); only if nothing stands out per-category does
/// this fall back to an overall comparison.
class GetSpendingInsight implements UseCase<SpendingInsight, GetInsightParams> {
  const GetSpendingInsight(this._repository);

  final ExpenseRepository _repository;

  static const int _lookbackMonths = 3;
  static const double _significantChangePercent = 15;

  @override
  Future<Either<Failure, SpendingInsight>> call(GetInsightParams params) async {
    final result = await _repository.getAllExpenses();

    return result.map((expenses) {
      final referenceMonth = DateTime(params.month.year, params.month.month);

      // DateTime normalizes month overflow/underflow automatically, so this
      // correctly walks back across a year boundary (e.g. Feb -> Jan -> Dec).
      final priorMonths = List.generate(
        _lookbackMonths,
        (i) => DateTime(referenceMonth.year, referenceMonth.month - (i + 1)),
      );

      final hasHistory = priorMonths.any((m) => _totalForMonth(expenses, m) > 0);
      if (!hasHistory) {
        return const SpendingInsight(
          message: 'Add a few more weeks of expenses to unlock spending insights.',
          trend: InsightTrend.insufficientData,
        );
      }

      final currentTotal = _totalForMonth(expenses, referenceMonth);
      final currentByCategory = _byCategoryForMonth(expenses, referenceMonth);

      final priorTotals = priorMonths.map((m) => _totalForMonth(expenses, m)).toList();
      final averageTotal = priorTotals.reduce((a, b) => a + b) / priorTotals.length;
      final overallChangePercent =
          averageTotal == 0 ? 0.0 : ((currentTotal - averageTotal) / averageTotal) * 100;

      ExpenseCategory? standoutCategory;
      double standoutChangePercent = 0;

      for (final category in ExpenseCategory.values) {
        final priorCategoryAverage = priorMonths
                .map((m) => _byCategoryForMonth(expenses, m)[category] ?? 0)
                .reduce((a, b) => a + b) /
            _lookbackMonths;
        if (priorCategoryAverage <= 0) continue;

        final currentCategoryTotal = currentByCategory[category] ?? 0;
        final changePercent =
            ((currentCategoryTotal - priorCategoryAverage) / priorCategoryAverage) * 100;

        if (changePercent.abs() > standoutChangePercent.abs() &&
            changePercent.abs() >= _significantChangePercent) {
          standoutChangePercent = changePercent;
          standoutCategory = category;
        }
      }

      if (standoutCategory != null) {
        final direction = standoutChangePercent >= 0 ? 'more' : 'less';
        return SpendingInsight(
          message: "You've spent ${standoutChangePercent.abs().toStringAsFixed(0)}% $direction "
              "on ${standoutCategory.label} this month than your $_lookbackMonths-month average.",
          trend: standoutChangePercent >= 0 ? InsightTrend.up : InsightTrend.down,
        );
      }

      if (overallChangePercent.abs() < 5) {
        return const SpendingInsight(
          message: "You're right around your usual spending pace this month.",
          trend: InsightTrend.neutral,
        );
      }

      final direction = overallChangePercent >= 0 ? 'more' : 'less';
      return SpendingInsight(
        message: "You've spent ${overallChangePercent.abs().toStringAsFixed(0)}% $direction "
            "overall than your $_lookbackMonths-month average.",
        trend: overallChangePercent >= 0 ? InsightTrend.up : InsightTrend.down,
      );
    });
  }

  double _totalForMonth(List<Expense> expenses, DateTime month) {
    return expenses
        .where((e) => e.date.year == month.year && e.date.month == month.month)
        .fold(0.0, (sum, e) => sum + e.amount);
  }

  Map<ExpenseCategory, double> _byCategoryForMonth(List<Expense> expenses, DateTime month) {
    final map = <ExpenseCategory, double>{};
    for (final expense in expenses) {
      if (expense.date.year == month.year && expense.date.month == month.month) {
        map.update(expense.category, (v) => v + expense.amount, ifAbsent: () => expense.amount);
      }
    }
    return map;
  }
}

class GetInsightParams extends Equatable {
  const GetInsightParams(this.month);

  final DateTime month;

  @override
  List<Object?> get props => [month];
}
