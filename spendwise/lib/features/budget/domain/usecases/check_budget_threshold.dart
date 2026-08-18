import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:spendwise/core/error/failures.dart';
import 'package:spendwise/core/usecase/usecase.dart';
import 'package:spendwise/features/budget/domain/entities/budget.dart';
import 'package:spendwise/features/budget/domain/entities/budget_alert_check.dart';
import 'package:spendwise/features/budget/domain/repositories/budget_repository.dart';

/// Decides whether crossing 80% or 100% of the monthly budget should
/// trigger a notification right now.
///
/// Escalation-only: if 100% has already been reached, that's what's
/// reported even if 80% hasn't been individually acknowledged yet. Each
/// threshold only fires once per month — [BudgetRepository.markThresholdNotified]
/// records that so a reload doesn't re-alert.
///
/// Deliberately takes [CheckBudgetThresholdParams.monthSpend] as a plain
/// number rather than a list of expenses: the budget feature doesn't need
/// to know what an "Expense" is, only how much was spent.
class CheckBudgetThreshold implements UseCase<BudgetAlertCheck, CheckBudgetThresholdParams> {
  const CheckBudgetThreshold(this._repository);

  final BudgetRepository _repository;

  static const List<int> _thresholds = [100, 80];

  @override
  Future<Either<Failure, BudgetAlertCheck>> call(CheckBudgetThresholdParams params) async {
    final budgetResult = await _repository.getBudget();

    Failure? failure;
    Budget? budget;
    budgetResult.fold((l) => failure = l, (r) => budget = r);
    if (failure != null) return Left(failure!);

    final currentBudget = budget!;
    if (!currentBudget.isSet) return const Right(BudgetAlertCheck.none());

    final notifiedResult = await _repository.getNotifiedThresholds();
    Set<String>? notified;
    notifiedResult.fold((l) => failure = l, (r) => notified = r);
    if (failure != null) return Left(failure!);

    final percentUsed = (params.monthSpend / currentBudget.monthlyLimit) * 100;
    final monthKey = '${params.month.year}-${params.month.month.toString().padLeft(2, '0')}';

    for (final threshold in _thresholds) {
      final key = '$monthKey-$threshold';
      if (percentUsed >= threshold && !notified!.contains(key)) {
        await _repository.markThresholdNotified(key);
        return Right(BudgetAlertCheck(
          shouldAlert: true,
          thresholdKey: key,
          thresholdPercent: threshold,
          monthlyLimit: currentBudget.monthlyLimit,
        ));
      }
    }

    return const Right(BudgetAlertCheck.none());
  }
}

class CheckBudgetThresholdParams extends Equatable {
  const CheckBudgetThresholdParams({required this.monthSpend, required this.month});

  final double monthSpend;
  final DateTime month;

  @override
  List<Object?> get props => [monthSpend, month];
}
