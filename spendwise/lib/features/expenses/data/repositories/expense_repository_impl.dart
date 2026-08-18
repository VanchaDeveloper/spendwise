import 'package:dartz/dartz.dart';
import 'package:spendwise/core/error/exceptions.dart';
import 'package:spendwise/core/error/failures.dart';
import 'package:spendwise/features/expenses/data/datasources/expense_local_data_source.dart';
import 'package:spendwise/features/expenses/data/models/expense_model.dart';
import 'package:spendwise/features/expenses/domain/entities/expense.dart';
import 'package:spendwise/features/expenses/domain/repositories/expense_repository.dart';

class ExpenseRepositoryImpl implements ExpenseRepository {
  ExpenseRepositoryImpl(this._localDataSource);

  final ExpenseLocalDataSource _localDataSource;

  @override
  Future<Either<Failure, List<Expense>>> getAllExpenses() async {
    try {
      final expenses = await _localDataSource.getAllExpenses();
      expenses.sort((a, b) => b.date.compareTo(a.date));
      return Right(expenses);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, Expense>> addExpense(Expense expense) async {
    try {
      final expenses = await _localDataSource.getAllExpenses();
      final model = ExpenseModel.fromEntity(expense);
      expenses.add(model);
      await _localDataSource.saveAllExpenses(expenses);
      return Right(model);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, Expense>> updateExpense(Expense expense) async {
    try {
      final expenses = await _localDataSource.getAllExpenses();
      final index = expenses.indexWhere((e) => e.id == expense.id);
      if (index == -1) {
        return const Left(NotFoundFailure('This expense no longer exists.'));
      }
      final model = ExpenseModel.fromEntity(expense);
      expenses[index] = model;
      await _localDataSource.saveAllExpenses(expenses);
      return Right(model);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, void>> deleteExpense(String id) async {
    try {
      final expenses = await _localDataSource.getAllExpenses();
      expenses.removeWhere((e) => e.id == id);
      await _localDataSource.saveAllExpenses(expenses);
      return const Right(null);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    }
  }
}
