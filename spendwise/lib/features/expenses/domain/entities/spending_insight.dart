import 'package:equatable/equatable.dart';

enum InsightTrend { up, down, neutral, insufficientData }

/// A single human-readable observation about this month's spending versus
/// the recent baseline — e.g. "You've spent 42% more on Food this month
/// than your 3-month average."
class SpendingInsight extends Equatable {
  const SpendingInsight({required this.message, required this.trend});

  final String message;
  final InsightTrend trend;

  @override
  List<Object?> get props => [message, trend];
}
