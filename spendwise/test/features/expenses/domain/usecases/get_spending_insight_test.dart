import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spendwise/features/expenses/domain/entities/expense.dart';
import 'package:spendwise/features/expenses/domain/entities/expense_category.dart';
import 'package:spendwise/features/expenses/domain/entities/spending_insight.dart';
import 'package:spendwise/features/expenses/domain/repositories/expense_repository.dart';
import 'package:spendwise/features/expenses/domain/usecases/get_spending_insight.dart';

class MockExpenseRepository extends Mock implements ExpenseRepository {}

void main() {
  late GetSpendingInsight usecase;
  late MockExpenseRepository repository;

  setUp(() {
    repository = MockExpenseRepository();
    usecase = GetSpendingInsight(repository);
  });

  Expense expense({
    required String id,
    required double amount,
    required ExpenseCategory category,
    required DateTime date,
  }) {
    return Expense(id: id, title: 'x', amount: amount, category: category, date: date);
  }

  test('reports insufficient data when there is no prior-month history', () async {
    final expenses = [
      expense(id: '1', amount: 500, category: ExpenseCategory.food, date: DateTime(2026, 8, 1)),
    ];
    when(() => repository.getAllExpenses()).thenAnswer((_) async => Right(expenses));

    final result = await usecase(GetInsightParams(DateTime(2026, 8, 1)));

    final insight = result.getOrElse(
      () => const SpendingInsight(message: '', trend: InsightTrend.neutral),
    );
    expect(insight.trend, InsightTrend.insufficientData);
  });

  test('flags a category that spiked well above its 3-month average', () async {
    final expenses = [
      // 3-month baseline: ~200/month on Food.
      expense(id: '1', amount: 200, category: ExpenseCategory.food, date: DateTime(2026, 5, 10)),
      expense(id: '2', amount: 200, category: ExpenseCategory.food, date: DateTime(2026, 6, 10)),
      expense(id: '3', amount: 200, category: ExpenseCategory.food, date: DateTime(2026, 7, 10)),
      // Current month: a big jump on Food.
      expense(id: '4', amount: 900, category: ExpenseCategory.food, date: DateTime(2026, 8, 5)),
    ];
    when(() => repository.getAllExpenses()).thenAnswer((_) async => Right(expenses));

    final result = await usecase(GetInsightParams(DateTime(2026, 8, 1)));

    final insight = result.getOrElse(
      () => const SpendingInsight(message: '', trend: InsightTrend.neutral),
    );
    expect(insight.trend, InsightTrend.up);
    expect(insight.message, contains('Food'));
  });

  test('reports neutral when spending is close to the average', () async {
    final expenses = [
      expense(id: '1', amount: 500, category: ExpenseCategory.food, date: DateTime(2026, 5, 10)),
      expense(id: '2', amount: 500, category: ExpenseCategory.food, date: DateTime(2026, 6, 10)),
      expense(id: '3', amount: 500, category: ExpenseCategory.food, date: DateTime(2026, 7, 10)),
      expense(id: '4', amount: 510, category: ExpenseCategory.food, date: DateTime(2026, 8, 5)),
    ];
    when(() => repository.getAllExpenses()).thenAnswer((_) async => Right(expenses));

    final result = await usecase(GetInsightParams(DateTime(2026, 8, 1)));

    final insight = result.getOrElse(
      () => const SpendingInsight(message: '', trend: InsightTrend.up),
    );
    expect(insight.trend, InsightTrend.neutral);
  });
}
