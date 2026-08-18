import 'package:equatable/equatable.dart';
import 'package:spendwise/features/expenses/domain/entities/expense_category.dart';

class ExpenseSummary extends Equatable {
  const ExpenseSummary({
    required this.total,
    required this.byCategory,
    required this.transactionCount,
  });

  factory ExpenseSummary.empty() => const ExpenseSummary(
        total: 0,
        byCategory: {},
        transactionCount: 0,
      );

  final double total;
  final Map<ExpenseCategory, double> byCategory;
  final int transactionCount;

  double percentageOf(ExpenseCategory category) {
    if (total == 0) return 0;
    return ((byCategory[category] ?? 0) / total) * 100;
  }

  @override
  List<Object?> get props => [total, byCategory, transactionCount];
}
