import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spendwise/core/notifications/notification_service.dart';
import 'package:spendwise/core/usecase/usecase.dart';
import 'package:spendwise/features/budget/domain/entities/budget.dart';
import 'package:spendwise/features/budget/domain/entities/budget_alert_check.dart';
import 'package:spendwise/features/budget/domain/usecases/check_budget_threshold.dart';
import 'package:spendwise/features/budget/domain/usecases/get_budget.dart';
import 'package:spendwise/features/expenses/domain/entities/expense.dart';
import 'package:spendwise/features/expenses/domain/entities/expense_category.dart';
import 'package:spendwise/features/expenses/domain/entities/expense_summary.dart';
import 'package:spendwise/features/expenses/domain/entities/spending_insight.dart';
import 'package:spendwise/features/expenses/domain/usecases/add_expense.dart';
import 'package:spendwise/features/expenses/domain/usecases/delete_expense.dart';
import 'package:spendwise/features/expenses/domain/usecases/detect_recurring_expenses.dart';
import 'package:spendwise/features/expenses/domain/usecases/get_all_expenses.dart';
import 'package:spendwise/features/expenses/domain/usecases/get_expense_summary.dart';
import 'package:spendwise/features/expenses/domain/usecases/get_spending_insight.dart';
import 'package:spendwise/features/expenses/domain/usecases/update_expense.dart';
import 'package:spendwise/features/expenses/presentation/bloc/expense_bloc.dart';
import 'package:spendwise/features/expenses/presentation/pages/home_page.dart';

class MockGetAllExpenses extends Mock implements GetAllExpenses {}

class MockAddExpense extends Mock implements AddExpense {}

class MockUpdateExpense extends Mock implements UpdateExpense {}

class MockDeleteExpense extends Mock implements DeleteExpense {}

class MockGetExpenseSummary extends Mock implements GetExpenseSummary {}

class MockGetSpendingInsight extends Mock implements GetSpendingInsight {}

class MockDetectRecurringExpenses extends Mock implements DetectRecurringExpenses {}

class MockGetBudget extends Mock implements GetBudget {}

class MockCheckBudgetThreshold extends Mock implements CheckBudgetThreshold {}

class MockNotificationService extends Mock implements NotificationService {}

void main() {
  late MockGetAllExpenses mockGetAllExpenses;
  late MockAddExpense mockAddExpense;
  late MockUpdateExpense mockUpdateExpense;
  late MockDeleteExpense mockDeleteExpense;
  late MockGetExpenseSummary mockGetExpenseSummary;
  late MockGetSpendingInsight mockGetSpendingInsight;
  late MockDetectRecurringExpenses mockDetectRecurringExpenses;
  late MockGetBudget mockGetBudget;
  late MockCheckBudgetThreshold mockCheckBudgetThreshold;
  late MockNotificationService mockNotificationService;

  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(GetSummaryParams(DateTime(2026, 1, 1)));
    registerFallbackValue(GetInsightParams(DateTime(2026, 1, 1)));
    registerFallbackValue(
      CheckBudgetThresholdParams(monthSpend: 0, month: DateTime(2026, 1, 1)),
    );
  });

  setUp(() {
    mockGetAllExpenses = MockGetAllExpenses();
    mockAddExpense = MockAddExpense();
    mockUpdateExpense = MockUpdateExpense();
    mockDeleteExpense = MockDeleteExpense();
    mockGetExpenseSummary = MockGetExpenseSummary();
    mockGetSpendingInsight = MockGetSpendingInsight();
    mockDetectRecurringExpenses = MockDetectRecurringExpenses();
    mockGetBudget = MockGetBudget();
    mockCheckBudgetThreshold = MockCheckBudgetThreshold();
    mockNotificationService = MockNotificationService();

    // Defaults so screens that don't specifically test these features
    // still get a well-formed (empty) result instead of a MissingStubError.
    when(() => mockGetSpendingInsight(any())).thenAnswer(
      (_) async => const Right(
        SpendingInsight(message: 'insufficient', trend: InsightTrend.insufficientData),
      ),
    );
    when(() => mockDetectRecurringExpenses(any())).thenAnswer((_) async => const Right([]));
    when(() => mockGetBudget(any())).thenAnswer((_) async => const Right(Budget(monthlyLimit: 0)));
    when(() => mockCheckBudgetThreshold(any()))
        .thenAnswer((_) async => const Right(BudgetAlertCheck.none()));
  });

  ExpenseBloc buildBloc() => ExpenseBloc(
        getAllExpenses: mockGetAllExpenses,
        addExpense: mockAddExpense,
        updateExpense: mockUpdateExpense,
        deleteExpense: mockDeleteExpense,
        getExpenseSummary: mockGetExpenseSummary,
        getSpendingInsight: mockGetSpendingInsight,
        detectRecurringExpenses: mockDetectRecurringExpenses,
        getBudget: mockGetBudget,
        checkBudgetThreshold: mockCheckBudgetThreshold,
        notificationService: mockNotificationService,
      );

  Widget buildTestApp(ExpenseBloc bloc) {
    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(path: '/', builder: (_, __) => const HomePage()),
        GoRoute(path: '/add', builder: (_, __) => const Scaffold(body: Text('add page'))),
        GoRoute(path: '/statistics', builder: (_, __) => const Scaffold(body: Text('stats page'))),
        GoRoute(path: '/budget', builder: (_, __) => const Scaffold(body: Text('budget page'))),
        GoRoute(
          path: '/subscriptions',
          builder: (_, __) => const Scaffold(body: Text('subscriptions page')),
        ),
        GoRoute(path: '/edit/:id', builder: (_, __) => const Scaffold(body: Text('edit page'))),
      ],
    );

    return BlocProvider<ExpenseBloc>.value(
      value: bloc,
      child: MaterialApp.router(routerConfig: router),
    );
  }

  testWidgets('renders each expense returned by GetAllExpenses', (tester) async {
    final expenses = [
      Expense(
        id: '1',
        title: 'Coffee',
        amount: 150,
        category: ExpenseCategory.food,
        date: DateTime(2026, 8, 1),
      ),
      Expense(
        id: '2',
        title: 'Metro card',
        amount: 400,
        category: ExpenseCategory.transport,
        date: DateTime(2026, 8, 2),
      ),
    ];

    when(() => mockGetAllExpenses(any())).thenAnswer((_) async => Right(expenses));
    when(() => mockGetExpenseSummary(any())).thenAnswer(
      (_) async => Right(ExpenseSummary(total: 550, byCategory: const {}, transactionCount: 2)),
    );

    final bloc = buildBloc();
    addTearDown(bloc.close);

    await tester.pumpWidget(buildTestApp(bloc));
    await tester.pumpAndSettle();

    expect(find.text('Coffee'), findsOneWidget);
    expect(find.text('Metro card'), findsOneWidget);
    expect(find.text('No expenses yet'), findsNothing);
  });

  testWidgets('shows the empty state when there are no expenses', (tester) async {
    when(() => mockGetAllExpenses(any())).thenAnswer((_) async => const Right([]));
    when(() => mockGetExpenseSummary(any()))
        .thenAnswer((_) async => Right(ExpenseSummary.empty()));

    final bloc = buildBloc();
    addTearDown(bloc.close);

    await tester.pumpWidget(buildTestApp(bloc));
    await tester.pumpAndSettle();

    expect(find.text('No expenses yet'), findsOneWidget);
  });

  testWidgets('swiping an expense away dispatches DeleteExpenseRequested', (tester) async {
    final expense = Expense(
      id: '1',
      title: 'Coffee',
      amount: 150,
      category: ExpenseCategory.food,
      date: DateTime(2026, 8, 1),
    );

    when(() => mockGetAllExpenses(any())).thenAnswer((_) async => Right([expense]));
    when(() => mockGetExpenseSummary(any())).thenAnswer(
      (_) async => Right(ExpenseSummary(total: 150, byCategory: const {}, transactionCount: 1)),
    );
    when(() => mockDeleteExpense(any())).thenAnswer((_) async => const Right(null));

    final bloc = buildBloc();
    addTearDown(bloc.close);

    await tester.pumpWidget(buildTestApp(bloc));
    await tester.pumpAndSettle();

    expect(find.text('Coffee'), findsOneWidget);

    await tester.drag(find.text('Coffee'), const Offset(-500, 0));
    await tester.pumpAndSettle();

    verify(() => mockDeleteExpense('1')).called(1);
  });

  testWidgets('shows a budget progress bar once a budget is set', (tester) async {
    when(() => mockGetAllExpenses(any())).thenAnswer((_) async => const Right([]));
    when(() => mockGetExpenseSummary(any()))
        .thenAnswer((_) async => Right(ExpenseSummary.empty()));
    when(() => mockGetBudget(any()))
        .thenAnswer((_) async => const Right(Budget(monthlyLimit: 5000)));

    final bloc = buildBloc();
    addTearDown(bloc.close);

    await tester.pumpWidget(buildTestApp(bloc));
    await tester.pumpAndSettle();

    expect(find.text('Monthly budget'), findsOneWidget);
  });
}
