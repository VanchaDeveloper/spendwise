import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spendwise/core/error/failures.dart';
import 'package:spendwise/features/expenses/domain/entities/expense.dart';
import 'package:spendwise/features/expenses/domain/entities/expense_category.dart';
import 'package:spendwise/features/expenses/domain/repositories/expense_repository.dart';
import 'package:spendwise/features/expenses/domain/usecases/add_expense.dart';

class MockExpenseRepository extends Mock implements ExpenseRepository {}

void main() {
  late AddExpense usecase;
  late MockExpenseRepository repository;

  setUp(() {
    repository = MockExpenseRepository();
    usecase = AddExpense(repository);
  });

  final tExpense = Expense(
    id: '1',
    title: 'Coffee',
    amount: 150,
    category: ExpenseCategory.food,
    date: DateTime(2026, 8, 1),
  );

  test('delegates to the repository when the expense is valid', () async {
    when(() => repository.addExpense(tExpense)).thenAnswer((_) async => Right(tExpense));

    final result = await usecase(AddExpenseParams(tExpense));

    expect(result, Right(tExpense));
    verify(() => repository.addExpense(tExpense)).called(1);
  });

  test('returns ValidationFailure without touching the repository when the title is blank', () async {
    final invalid = tExpense.copyWith(title: '   ');

    final result = await usecase(AddExpenseParams(invalid));

    expect(result, isA<Left<Failure, Expense>>());
    verifyNever(() => repository.addExpense(any()));
  });

  test('returns ValidationFailure without touching the repository when the amount is zero', () async {
    final invalid = tExpense.copyWith(amount: 0);

    final result = await usecase(AddExpenseParams(invalid));

    expect(result, isA<Left<Failure, Expense>>());
    verifyNever(() => repository.addExpense(any()));
  });
}
