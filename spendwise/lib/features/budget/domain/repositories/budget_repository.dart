import 'package:dartz/dartz.dart';
import 'package:spendwise/core/error/failures.dart';
import 'package:spendwise/features/budget/domain/entities/budget.dart';

abstract class BudgetRepository {
  Future<Either<Failure, Budget>> getBudget();

  Future<Either<Failure, void>> setBudget(double monthlyLimit);

  /// Threshold keys (e.g. "2026-08-80") already notified, so the same
  /// crossing doesn't trigger a notification every time the app reloads.
  Future<Either<Failure, Set<String>>> getNotifiedThresholds();

  Future<Either<Failure, void>> markThresholdNotified(String key);
}
