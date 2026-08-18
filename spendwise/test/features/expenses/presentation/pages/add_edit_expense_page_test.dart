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
import 'package:spendwise/features/expenses/presentation/pages/add_edit_expense_page.dart';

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
  late ExpenseBloc bloc;

  final fallbackExpense = Expense(
    id: 'fallback',
    title: 'fallback',
    amount: 1,
    category: ExpenseCategory.other,
    date: DateTime(2026, 1, 1),
  );

  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(AddExpenseParams(fallbackExpense));
    registerFallbackValue(UpdateExpenseParams(fallbackExpense));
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

    // The bloc reloads (and recomputes everything) after a successful
    // add/update, so every use case needs a default stub even in tests
    // that don't assert on it directly.
    when(() => mockGetAllExpenses(any())).thenAnswer((_) async => const Right([]));
    when(() => mockGetExpenseSummary(any()))
        .thenAnswer((_) async => Right(ExpenseSummary.empty()));
    when(() => mockGetSpendingInsight(any())).thenAnswer(
      (_) async => const Right(
        SpendingInsight(message: 'insufficient', trend: InsightTrend.insufficientData),
      ),
    );
    when(() => mockDetectRecurringExpenses(any())).thenAnswer((_) async => const Right([]));
    when(() => mockGetBudget(any())).thenAnswer((_) async => const Right(Budget(monthlyLimit: 0)));
    when(() => mockCheckBudgetThreshold(any()))
        .thenAnswer((_) async => const Right(BudgetAlertCheck.none()));

    bloc = ExpenseBloc(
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
  });

  tearDown(() => bloc.close());

  testWidgets(
    'shows validation errors and never calls AddExpense when fields are empty',
    (tester) async {
      final router = GoRouter(
        initialLocation: '/',
        routes: [
          GoRoute(path: '/', builder: (_, __) => const Scaffold(body: Text('home'))),
          GoRoute(path: '/add', builder: (_, __) => const AddEditExpensePage()),
        ],
      );

      await tester.pumpWidget(
        BlocProvider<ExpenseBloc>.value(
          value: bloc,
          child: MaterialApp.router(routerConfig: router),
        ),
      );
      await tester.pumpAndSettle();

      final homeContext = tester.element(find.byType(Scaffold).first);
      GoRouter.of(homeContext).push('/add');
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(FilledButton, 'Add expense'));
      await tester.pumpAndSettle();

      expect(find.text('Give this expense a title.'), findsOneWidget);
      expect(find.text('Enter a valid amount.'), findsOneWidget);
      verifyNever(() => mockAddExpense(any()));
    },
  );

  testWidgets('submits a valid new expense, calls AddExpense, and pops back', (tester) async {
    when(() => mockAddExpense(any())).thenAnswer((_) async => Right(fallbackExpense));

    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(path: '/', builder: (_, __) => const Scaffold(body: Text('home'))),
        GoRoute(path: '/add', builder: (_, __) => const AddEditExpensePage()),
      ],
    );

    await tester.pumpWidget(
      BlocProvider<ExpenseBloc>.value(
        value: bloc,
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();

    final homeContext = tester.element(find.byType(Scaffold).first);
    GoRouter.of(homeContext).push('/add');
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).at(0), 'Coffee');
    await tester.enterText(find.byType(TextFormField).at(1), '150');
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FilledButton, 'Add expense'));
    await tester.pumpAndSettle();

    final captured =
        verify(() => mockAddExpense(captureAny())).captured.single as AddExpenseParams;
    expect(captured.expense.title, 'Coffee');
    expect(captured.expense.amount, 150);

    expect(find.text('home'), findsOneWidget);
  });

  testWidgets('pre-fills the form when editing and calls UpdateExpense on submit', (tester) async {
    final existing = Expense(
      id: 'abc',
      title: 'Groceries',
      amount: 899,
      category: ExpenseCategory.shopping,
      date: DateTime(2026, 8, 5),
    );

    when(() => mockUpdateExpense(any())).thenAnswer((_) async => Right(existing));

    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(path: '/', builder: (_, __) => const Scaffold(body: Text('home'))),
        GoRoute(
          path: '/edit',
          builder: (_, __) => AddEditExpensePage(editingExpense: existing),
        ),
      ],
    );

    await tester.pumpWidget(
      BlocProvider<ExpenseBloc>.value(
        value: bloc,
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();

    final homeContext = tester.element(find.byType(Scaffold).first);
    GoRouter.of(homeContext).push('/edit');
    await tester.pumpAndSettle();

    expect(find.text('Groceries'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Save changes'));
    await tester.pumpAndSettle();

    final captured =
        verify(() => mockUpdateExpense(captureAny())).captured.single as UpdateExpenseParams;
    expect(captured.expense.id, 'abc');
    expect(captured.expense.title, 'Groceries');
  });
}
