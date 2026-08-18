import 'package:equatable/equatable.dart';
import 'package:spendwise/features/expenses/domain/entities/expense.dart';

abstract class ExpenseEvent extends Equatable {
  const ExpenseEvent();

  @override
  List<Object?> get props => [];
}

/// Loads all expenses and recomputes the summary for [month] (or the
/// current month, if omitted).
class LoadExpenses extends ExpenseEvent {
  const LoadExpenses({this.month});

  final DateTime? month;

  @override
  List<Object?> get props => [month];
}

class AddExpenseRequested extends ExpenseEvent {
  const AddExpenseRequested(this.expense);

  final Expense expense;

  @override
  List<Object?> get props => [expense];
}

class UpdateExpenseRequested extends ExpenseEvent {
  const UpdateExpenseRequested(this.expense);

  final Expense expense;

  @override
  List<Object?> get props => [expense];
}

class DeleteExpenseRequested extends ExpenseEvent {
  const DeleteExpenseRequested(this.id);

  final String id;

  @override
  List<Object?> get props => [id];
}
