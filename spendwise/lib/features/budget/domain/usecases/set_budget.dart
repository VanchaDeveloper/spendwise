import 'package:dartz/dartz.dart';
import 'package:spendwise/core/error/failures.dart';
import 'package:spendwise/core/usecase/usecase.dart';
import 'package:spendwise/features/budget/domain/repositories/budget_repository.dart';

class SetBudget implements UseCase<void, double> {
  const SetBudget(this._repository);

  final BudgetRepository _repository;

  @override
  Future<Either<Failure, void>> call(double monthlyLimit) {
    if (monthlyLimit <= 0) {
      return Future.value(const Left(ValidationFailure('Enter a budget greater than zero.')));
    }
    return _repository.setBudget(monthlyLimit);
  }
}
