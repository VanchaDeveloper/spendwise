import 'package:dartz/dartz.dart';
import 'package:spendwise/core/error/failures.dart';
import 'package:spendwise/features/expenses/domain/entities/expense.dart';

abstract class ExpenseRepository {
  Future<Either<Failure, List<Expense>>> getAllExpenses();

  Future<Either<Failure, Expense>> addExpense(Expense expense);

  Future<Either<Failure, Expense>> updateExpense(Expense expense);

  Future<Either<Failure, void>> deleteExpense(String id);
}
