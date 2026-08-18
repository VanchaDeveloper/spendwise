import 'package:equatable/equatable.dart';
import 'package:spendwise/features/expenses/domain/entities/expense.dart';
import 'package:spendwise/features/expenses/domain/entities/expense_summary.dart';
import 'package:spendwise/features/expenses/domain/entities/recurring_expense.dart';
import 'package:spendwise/features/expenses/domain/entities/spending_insight.dart';

enum ExpenseStatus { initial, loading, success, failure }

class ExpenseState extends Equatable {
  const ExpenseState({
    this.status = ExpenseStatus.initial,
    this.expenses = const [],
    this.summary,
    this.insight,
    this.recurringExpenses = const [],
    this.budgetLimit = 0,
    this.errorMessage,
    this.selectedMonth,
  });

  final ExpenseStatus status;
  final List<Expense> expenses;
  final ExpenseSummary? summary;
  final SpendingInsight? insight;
  final List<RecurringExpense> recurringExpenses;
  final double budgetLimit;
  final String? errorMessage;
  final DateTime? selectedMonth;

  bool get isEmpty => status == ExpenseStatus.success && expenses.isEmpty;

  ExpenseState copyWith({
    ExpenseStatus? status,
    List<Expense>? expenses,
    ExpenseSummary? summary,
    SpendingInsight? insight,
    List<RecurringExpense>? recurringExpenses,
    double? budgetLimit,
    String? errorMessage,
    DateTime? selectedMonth,
  }) {
    return ExpenseState(
      status: status ?? this.status,
      expenses: expenses ?? this.expenses,
      summary: summary ?? this.summary,
      insight: insight ?? this.insight,
      recurringExpenses: recurringExpenses ?? this.recurringExpenses,
      budgetLimit: budgetLimit ?? this.budgetLimit,
      errorMessage: errorMessage,
      selectedMonth: selectedMonth ?? this.selectedMonth,
    );
  }

  @override
  List<Object?> get props => [
        status,
        expenses,
        summary,
        insight,
        recurringExpenses,
        budgetLimit,
        errorMessage,
        selectedMonth,
      ];
}
