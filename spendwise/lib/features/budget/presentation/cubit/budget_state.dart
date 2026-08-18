import 'package:equatable/equatable.dart';

enum BudgetStatus { initial, loading, loaded, saving, saved, failure }

class BudgetState extends Equatable {
  const BudgetState({
    this.status = BudgetStatus.initial,
    this.monthlyLimit = 0,
    this.errorMessage,
  });

  final BudgetStatus status;
  final double monthlyLimit;
  final String? errorMessage;

  BudgetState copyWith({
    BudgetStatus? status,
    double? monthlyLimit,
    String? errorMessage,
  }) {
    return BudgetState(
      status: status ?? this.status,
      monthlyLimit: monthlyLimit ?? this.monthlyLimit,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, monthlyLimit, errorMessage];
}
