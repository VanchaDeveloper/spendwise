import 'package:dartz/dartz.dart';
import 'package:spendwise/core/error/failures.dart';
import 'package:spendwise/core/usecase/usecase.dart';
import 'package:spendwise/features/budget/domain/entities/budget.dart';
import 'package:spendwise/features/budget/domain/repositories/budget_repository.dart';

class GetBudget implements UseCase<Budget, NoParams> {
  const GetBudget(this._repository);

  final BudgetRepository _repository;

  @override
  Future<Either<Failure, Budget>> call(NoParams params) => _repository.getBudget();
}
