import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spendwise/core/usecase/usecase.dart';
import 'package:spendwise/features/expenses/domain/entities/expense.dart';
import 'package:spendwise/features/expenses/domain/entities/expense_category.dart';
import 'package:spendwise/features/expenses/domain/repositories/expense_repository.dart';
import 'package:spendwise/features/expenses/domain/usecases/detect_recurring_expenses.dart';

class MockExpenseRepository extends Mock implements ExpenseRepository {}

void main() {
  late DetectRecurringExpenses usecase;
  late MockExpenseRepository repository;

  setUp(() {
    repository = MockExpenseRepository();
    usecase = DetectRecurringExpenses(repository);
  });

  Expense expense({
    required String id,
    required String title,
    required double amount,
    required DateTime date,
  }) {
    return Expense(
      id: id,
      title: title,
      amount: amount,
      category: ExpenseCategory.entertainment,
      date: date,
    );
  }

  test('flags a same-title, same-amount, ~monthly charge as recurring', () async {
    final expenses = [
      expense(id: '1', title: 'Netflix', amount: 649, date: DateTime(2026, 6, 5)),
      expense(id: '2', title: 'Netflix', amount: 649, date: DateTime(2026, 7, 5)),
      expense(id: '3', title: 'Netflix', amount: 649, date: DateTime(2026, 8, 5)),
    ];
    when(() => repository.getAllExpenses()).thenAnswer((_) async => Right(expenses));

    final result = await usecase(const NoParams());

    final recurring = result.getOrElse(() => []);
    expect(recurring, hasLength(1));
    expect(recurring.first.title, 'Netflix');
    expect(recurring.first.occurrenceCount, 3);
  });

  test('does not flag a single occurrence', () async {
    final expenses = [
      expense(id: '1', title: 'Netflix', amount: 649, date: DateTime(2026, 8, 5)),
    ];
    when(() => repository.getAllExpenses()).thenAnswer((_) async => Right(expenses));

    final result = await usecase(const NoParams());

    expect(result.getOrElse(() => []), isEmpty);
  });

  test('does not flag charges with wildly different amounts', () async {
    final expenses = [
      expense(id: '1', title: 'Groceries', amount: 500, date: DateTime(2026, 6, 5)),
      expense(id: '2', title: 'Groceries', amount: 2000, date: DateTime(2026, 7, 5)),
    ];
    when(() => repository.getAllExpenses()).thenAnswer((_) async => Right(expenses));

    final result = await usecase(const NoParams());

    expect(result.getOrElse(() => []), isEmpty);
  });

  test('does not flag charges spaced only a few days apart', () async {
    final expenses = [
      expense(id: '1', title: 'Coffee', amount: 150, date: DateTime(2026, 8, 1)),
      expense(id: '2', title: 'Coffee', amount: 150, date: DateTime(2026, 8, 3)),
    ];
    when(() => repository.getAllExpenses()).thenAnswer((_) async => Right(expenses));

    final result = await usecase(const NoParams());

    expect(result.getOrElse(() => []), isEmpty);
  });
}
