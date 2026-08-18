import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:spendwise/core/error/failures.dart';
import 'package:spendwise/core/usecase/usecase.dart';
import 'package:spendwise/features/expenses/domain/entities/expense_category.dart';
import 'package:spendwise/features/expenses/domain/entities/expense_summary.dart';
import 'package:spendwise/features/expenses/domain/repositories/expense_repository.dart';

/// Computes a spending summary for a given month from the full expense list.
///
/// Aggregation lives here, in the domain layer, rather than in the bloc or
/// the data source - it's business logic ("what does 'this month's spend'
/// mean"), so it belongs in a use case where it can be tested in isolation.
class GetExpenseSummary implements UseCase<ExpenseSummary, GetSummaryParams> {
  const GetExpenseSummary(this._repository);

  final ExpenseRepository _repository;

  @override
  Future<Either<Failure, ExpenseSummary>> call(GetSummaryParams params) async {
    final result = await _repository.getAllExpenses();

    return result.map((expenses) {
      final monthExpenses = expenses.where((expense) {
        return expense.date.year == params.month.year &&
            expense.date.month == params.month.month;
      }).toList();

      final byCategory = <ExpenseCategory, double>{};
      double total = 0;

      for (final expense in monthExpenses) {
        total += expense.amount;
        byCategory.update(
          expense.category,
          (value) => value + expense.amount,
          ifAbsent: () => expense.amount,
        );
      }

      return ExpenseSummary(
        total: total,
        byCategory: byCategory,
        transactionCount: monthExpenses.length,
      );
    });
  }
}

class GetSummaryParams extends Equatable {
  const GetSummaryParams(this.month);

  final DateTime month;

  @override
  List<Object?> get props => [month];
}
