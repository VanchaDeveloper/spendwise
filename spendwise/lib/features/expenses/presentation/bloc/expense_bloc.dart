import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:spendwise/core/error/failures.dart';
import 'package:spendwise/core/notifications/notification_service.dart';
import 'package:spendwise/core/usecase/usecase.dart';
import 'package:spendwise/core/utils/currency_formatter.dart';
import 'package:spendwise/features/budget/domain/entities/budget.dart';
import 'package:spendwise/features/budget/domain/entities/budget_alert_check.dart';
import 'package:spendwise/features/budget/domain/usecases/check_budget_threshold.dart';
import 'package:spendwise/features/budget/domain/usecases/get_budget.dart';
import 'package:spendwise/features/expenses/domain/entities/expense.dart';
import 'package:spendwise/features/expenses/domain/entities/recurring_expense.dart';
import 'package:spendwise/features/expenses/domain/usecases/add_expense.dart';
import 'package:spendwise/features/expenses/domain/usecases/delete_expense.dart';
import 'package:spendwise/features/expenses/domain/usecases/detect_recurring_expenses.dart';
import 'package:spendwise/features/expenses/domain/usecases/get_all_expenses.dart';
import 'package:spendwise/features/expenses/domain/usecases/get_expense_summary.dart';
import 'package:spendwise/features/expenses/domain/usecases/get_spending_insight.dart';
import 'package:spendwise/features/expenses/domain/usecases/update_expense.dart';
import 'package:spendwise/features/expenses/presentation/bloc/expense_event.dart';
import 'package:spendwise/features/expenses/presentation/bloc/expense_state.dart';

class ExpenseBloc extends Bloc<ExpenseEvent, ExpenseState> {
  ExpenseBloc({
    required GetAllExpenses getAllExpenses,
    required AddExpense addExpense,
    required UpdateExpense updateExpense,
    required DeleteExpense deleteExpense,
    required GetExpenseSummary getExpenseSummary,
    required GetSpendingInsight getSpendingInsight,
    required DetectRecurringExpenses detectRecurringExpenses,
    required GetBudget getBudget,
    required CheckBudgetThreshold checkBudgetThreshold,
    required NotificationService notificationService,
  })  : _getAllExpenses = getAllExpenses,
        _addExpense = addExpense,
        _updateExpense = updateExpense,
        _deleteExpense = deleteExpense,
        _getExpenseSummary = getExpenseSummary,
        _getSpendingInsight = getSpendingInsight,
        _detectRecurringExpenses = detectRecurringExpenses,
        _getBudget = getBudget,
        _checkBudgetThreshold = checkBudgetThreshold,
        _notificationService = notificationService,
        super(const ExpenseState()) {
    on<LoadExpenses>(_onLoadExpenses);
    on<AddExpenseRequested>(_onAddExpense);
    on<UpdateExpenseRequested>(_onUpdateExpense);
    on<DeleteExpenseRequested>(_onDeleteExpense);
  }

  final GetAllExpenses _getAllExpenses;
  final AddExpense _addExpense;
  final UpdateExpense _updateExpense;
  final DeleteExpense _deleteExpense;
  final GetExpenseSummary _getExpenseSummary;
  final GetSpendingInsight _getSpendingInsight;
  final DetectRecurringExpenses _detectRecurringExpenses;
  final GetBudget _getBudget;
  final CheckBudgetThreshold _checkBudgetThreshold;
  final NotificationService _notificationService;

  Future<void> _onLoadExpenses(LoadExpenses event, Emitter<ExpenseState> emit) async {
    final month = event.month ?? state.selectedMonth ?? DateTime.now();
    emit(state.copyWith(status: ExpenseStatus.loading, selectedMonth: month));

    final expensesResult = await _getAllExpenses(const NoParams());

    Failure? failure;
    List<Expense>? expenses;
    expensesResult.fold((l) => failure = l, (r) => expenses = r);

    if (failure != null) {
      emit(state.copyWith(status: ExpenseStatus.failure, errorMessage: failure!.message));
      return;
    }

    final loadedExpenses = expenses!;

    final summaryResult = await _getExpenseSummary(GetSummaryParams(month));
    final insightResult = await _getSpendingInsight(GetInsightParams(month));
    final recurringResult = await _detectRecurringExpenses(const NoParams());
    final budgetResult = await _getBudget(const NoParams());

    final summary = summaryResult.fold((_) => null, (r) => r);
    final insight = insightResult.fold((_) => null, (r) => r);
    final recurring = recurringResult.fold((_) => const <RecurringExpense>[], (r) => r);
    final budget = budgetResult.fold((_) => const Budget(monthlyLimit: 0), (r) => r);

    emit(state.copyWith(
      status: ExpenseStatus.success,
      expenses: loadedExpenses,
      summary: summary,
      insight: insight,
      recurringExpenses: recurring,
      budgetLimit: budget.monthlyLimit,
    ));

    if (summary != null && budget.isSet) {
      await _maybeAlertBudget(summary.total, budget, month);
    }
  }

  Future<void> _maybeAlertBudget(double monthSpend, Budget budget, DateTime month) async {
    final alertResult = await _checkBudgetThreshold(
      CheckBudgetThresholdParams(monthSpend: monthSpend, month: month),
    );

    final alert = alertResult.fold((_) => const BudgetAlertCheck.none(), (r) => r);
    if (!alert.shouldAlert) return;

    final isExceeded = (alert.thresholdPercent ?? 0) >= 100;
    final limitText = CurrencyFormatter.format(alert.monthlyLimit ?? budget.monthlyLimit);

    await _notificationService.showBudgetAlert(
      id: month.year * 100 + month.month,
      title: isExceeded ? 'Budget exceeded' : 'Approaching your budget',
      body: isExceeded
          ? "You've crossed your $limitText monthly budget."
          : "You've used ${alert.thresholdPercent}% of your $limitText monthly budget.",
    );
  }

  Future<void> _onAddExpense(AddExpenseRequested event, Emitter<ExpenseState> emit) async {
    final result = await _addExpense(AddExpenseParams(event.expense));
    result.fold(
      (failure) => emit(state.copyWith(status: ExpenseStatus.failure, errorMessage: failure.message)),
      (_) => add(LoadExpenses(month: state.selectedMonth)),
    );
  }

  Future<void> _onUpdateExpense(UpdateExpenseRequested event, Emitter<ExpenseState> emit) async {
    final result = await _updateExpense(UpdateExpenseParams(event.expense));
    result.fold(
      (failure) => emit(state.copyWith(status: ExpenseStatus.failure, errorMessage: failure.message)),
      (_) => add(LoadExpenses(month: state.selectedMonth)),
    );
  }

  Future<void> _onDeleteExpense(DeleteExpenseRequested event, Emitter<ExpenseState> emit) async {
    final result = await _deleteExpense(event.id);
    result.fold(
      (failure) => emit(state.copyWith(status: ExpenseStatus.failure, errorMessage: failure.message)),
      (_) => add(LoadExpenses(month: state.selectedMonth)),
    );
  }
}
