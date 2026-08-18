import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:spendwise/core/error/failures.dart';
import 'package:spendwise/core/usecase/usecase.dart';
import 'package:spendwise/features/expenses/domain/entities/expense.dart';
import 'package:spendwise/features/expenses/domain/repositories/expense_repository.dart';

class UpdateExpense implements UseCase<Expense, UpdateExpenseParams> {
  const UpdateExpense(this._repository);

  final ExpenseRepository _repository;

  @override
  Future<Either<Failure, Expense>> call(UpdateExpenseParams params) {
    if (params.expense.title.trim().isEmpty) {
      return Future.value(const Left(ValidationFailure('Give this expense a title.')));
    }
    if (params.expense.amount <= 0) {
      return Future.value(const Left(ValidationFailure('Amount must be greater than zero.')));
    }
    return _repository.updateExpense(params.expense);
  }
}

class UpdateExpenseParams extends Equatable {
  const UpdateExpenseParams(this.expense);

  final Expense expense;

  @override
  List<Object?> get props => [expense];
}
