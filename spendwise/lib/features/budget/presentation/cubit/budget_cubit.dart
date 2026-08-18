import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:spendwise/core/usecase/usecase.dart';
import 'package:spendwise/features/budget/domain/usecases/get_budget.dart';
import 'package:spendwise/features/budget/domain/usecases/set_budget.dart';
import 'package:spendwise/features/budget/presentation/cubit/budget_state.dart';

/// A [Cubit], not a [Bloc]: this screen only ever does two things —
/// load a value, save a value — with no branching event types to map, so
/// the extra ceremony of a full Bloc isn't earning its keep here. The
/// expense list, which juggles several distinct user actions, is where a
/// Bloc's event-driven structure actually pays off.
class BudgetCubit extends Cubit<BudgetState> {
  BudgetCubit({required GetBudget getBudget, required SetBudget setBudget})
      : _getBudget = getBudget,
        _setBudget = setBudget,
        super(const BudgetState());

  final GetBudget _getBudget;
  final SetBudget _setBudget;

  Future<void> loadBudget() async {
    emit(state.copyWith(status: BudgetStatus.loading));
    final result = await _getBudget(const NoParams());
    result.fold(
      (failure) => emit(state.copyWith(status: BudgetStatus.failure, errorMessage: failure.message)),
      (budget) => emit(state.copyWith(status: BudgetStatus.loaded, monthlyLimit: budget.monthlyLimit)),
    );
  }

  Future<void> saveBudget(double amount) async {
    emit(state.copyWith(status: BudgetStatus.saving));
    final result = await _setBudget(amount);
    result.fold(
      (failure) => emit(state.copyWith(status: BudgetStatus.failure, errorMessage: failure.message)),
      (_) => emit(state.copyWith(status: BudgetStatus.saved, monthlyLimit: amount)),
    );
  }
}
