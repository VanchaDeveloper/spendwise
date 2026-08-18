import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spendwise/core/usecase/usecase.dart';
import 'package:spendwise/features/expenses/domain/entities/expense.dart';
import 'package:spendwise/features/expenses/domain/entities/expense_category.dart';
import 'package:spendwise/features/expenses/domain/repositories/expense_repository.dart';
import 'package:spendwise/features/expenses/domain/usecases/get_all_expenses.dart';

class MockExpenseRepository extends Mock implements ExpenseRepository {}

void main() {
  late GetAllExpenses usecase;
  late MockExpenseRepository repository;

  setUp(() {
    repository = MockExpenseRepository();
    usecase = GetAllExpenses(repository);
  });

  final tExpenses = [
    Expense(
      id: '1',
      title: 'Coffee',
      amount: 150,
      category: ExpenseCategory.food,
      date: DateTime(2026, 8, 1),
    ),
  ];

  test('returns the list of expenses from the repository', () async {
    when(() => repository.getAllExpenses()).thenAnswer((_) async => Right(tExpenses));

    final result = await usecase(const NoParams());

    expect(result, Right(tExpenses));
    verify(() => repository.getAllExpenses()).called(1);
    verifyNoMoreInteractions(repository);
  });
}
