import 'package:equatable/equatable.dart';

/// The result of checking this month's spend against the budget.
///
/// Deliberately carries raw numbers, not a formatted message — building the
/// human-readable notification text is a presentation-layer job, so this
/// stays reusable and easy to unit test.
class BudgetAlertCheck extends Equatable {
  const BudgetAlertCheck({
    required this.shouldAlert,
    this.thresholdKey,
    this.thresholdPercent,
    this.monthlyLimit,
  });

  const BudgetAlertCheck.none() : this(shouldAlert: false);

  final bool shouldAlert;
  final String? thresholdKey;
  final int? thresholdPercent;
  final double? monthlyLimit;

  @override
  List<Object?> get props => [shouldAlert, thresholdKey, thresholdPercent, monthlyLimit];
}
