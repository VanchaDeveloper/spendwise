import 'package:dartz/dartz.dart';
import 'package:spendwise/core/error/failures.dart';
import 'package:spendwise/core/usecase/usecase.dart';
import 'package:spendwise/features/expenses/domain/repositories/expense_repository.dart';

class DeleteExpense implements UseCase<void, String> {
  const DeleteExpense(this._repository);

  final ExpenseRepository _repository;

  @override
  Future<Either<Failure, void>> call(String id) {
    return _repository.deleteExpense(id);
  }
}
