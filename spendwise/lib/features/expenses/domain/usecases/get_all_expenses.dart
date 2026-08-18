import 'package:dartz/dartz.dart';
import 'package:spendwise/core/error/failures.dart';
import 'package:spendwise/core/usecase/usecase.dart';
import 'package:spendwise/features/expenses/domain/entities/expense.dart';
import 'package:spendwise/features/expenses/domain/repositories/expense_repository.dart';

class GetAllExpenses implements UseCase<List<Expense>, NoParams> {
  const GetAllExpenses(this._repository);

  final ExpenseRepository _repository;

  @override
  Future<Either<Failure, List<Expense>>> call(NoParams params) {
    return _repository.getAllExpenses();
  }
}
