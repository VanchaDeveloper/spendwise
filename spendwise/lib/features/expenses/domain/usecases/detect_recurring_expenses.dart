import 'package:dartz/dartz.dart';
import 'package:spendwise/core/error/failures.dart';
import 'package:spendwise/core/usecase/usecase.dart';
import 'package:spendwise/features/expenses/domain/entities/expense.dart';
import 'package:spendwise/features/expenses/domain/entities/recurring_expense.dart';
import 'package:spendwise/features/expenses/domain/repositories/expense_repository.dart';

/// Groups past expenses by (normalized) title and flags groups that look
/// like a recurring subscription: at least two occurrences, amounts within
/// [_amountTolerance] of each other, spaced roughly a month apart.
///
/// This is pure grouping/statistics over data already in the repository —
/// no new storage, no new dependency, fully unit-testable in isolation.
class DetectRecurringExpenses implements UseCase<List<RecurringExpense>, NoParams> {
  const DetectRecurringExpenses(this._repository);

  final ExpenseRepository _repository;

  static const int _minOccurrences = 2;
  static const double _minIntervalDays = 20;
  static const double _maxIntervalDays = 40;
  static const double _amountTolerance = 0.15; // 15%

  @override
  Future<Either<Failure, List<RecurringExpense>>> call(NoParams params) async {
    final result = await _repository.getAllExpenses();

    return result.map((expenses) {
      final groups = <String, List<Expense>>{};
      for (final expense in expenses) {
        final key = _normalize(expense.title);
        groups.putIfAbsent(key, () => []).add(expense);
      }

      final recurring = <RecurringExpense>[];

      for (final group in groups.values) {
        if (group.length < _minOccurrences) continue;

        final sorted = [...group]..sort((a, b) => a.date.compareTo(b.date));

        final amounts = sorted.map((e) => e.amount).toList();
        final averageAmount = amounts.reduce((a, b) => a + b) / amounts.length;
        final maxDeviation = amounts
            .map((amount) => (amount - averageAmount).abs() / averageAmount)
            .reduce((a, b) => a > b ? a : b);

        if (maxDeviation > _amountTolerance) continue;

        final intervals = <double>[];
        for (var i = 1; i < sorted.length; i++) {
          intervals.add(sorted[i].date.difference(sorted[i - 1].date).inDays.toDouble());
        }
        final averageInterval = intervals.reduce((a, b) => a + b) / intervals.length;

        if (averageInterval < _minIntervalDays || averageInterval > _maxIntervalDays) continue;

        recurring.add(RecurringExpense(
          title: sorted.last.title,
          category: sorted.last.category,
          averageAmount: averageAmount,
          occurrenceCount: sorted.length,
          lastDate: sorted.last.date,
          averageIntervalDays: averageInterval,
        ));
      }

      recurring.sort((a, b) => b.lastDate.compareTo(a.lastDate));
      return recurring;
    });
  }

  String _normalize(String title) => title.trim().toLowerCase();
}
