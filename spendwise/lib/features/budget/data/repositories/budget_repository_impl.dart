import 'package:dartz/dartz.dart';
import 'package:spendwise/core/error/exceptions.dart';
import 'package:spendwise/core/error/failures.dart';
import 'package:spendwise/features/budget/data/datasources/budget_local_data_source.dart';
import 'package:spendwise/features/budget/domain/entities/budget.dart';
import 'package:spendwise/features/budget/domain/repositories/budget_repository.dart';

class BudgetRepositoryImpl implements BudgetRepository {
  BudgetRepositoryImpl(this._localDataSource);

  final BudgetLocalDataSource _localDataSource;

  @override
  Future<Either<Failure, Budget>> getBudget() async {
    try {
      final limit = await _localDataSource.getMonthlyLimit();
      return Right(Budget(monthlyLimit: limit));
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, void>> setBudget(double monthlyLimit) async {
    try {
      await _localDataSource.setMonthlyLimit(monthlyLimit);
      return const Right(null);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, Set<String>>> getNotifiedThresholds() async {
    try {
      return Right(await _localDataSource.getNotifiedThresholds());
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, void>> markThresholdNotified(String key) async {
    try {
      final current = await _localDataSource.getNotifiedThresholds();
      await _localDataSource.saveNotifiedThresholds({...current, key});
      return const Right(null);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    }
  }
}
