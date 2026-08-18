import 'package:equatable/equatable.dart';
import 'package:spendwise/features/expenses/domain/entities/expense_category.dart';

/// A group of past expenses that look like the same recurring charge —
/// same (normalized) title, similar amount, roughly monthly cadence.
class RecurringExpense extends Equatable {
  const RecurringExpense({
    required this.title,
    required this.category,
    required this.averageAmount,
    required this.occurrenceCount,
    required this.lastDate,
    required this.averageIntervalDays,
  });

  final String title;
  final ExpenseCategory category;
  final double averageAmount;
  final int occurrenceCount;
  final DateTime lastDate;
  final double averageIntervalDays;

  DateTime get nextExpectedDate => lastDate.add(Duration(days: averageIntervalDays.round()));

  @override
  List<Object?> get props =>
      [title, category, averageAmount, occurrenceCount, lastDate, averageIntervalDays];
}
