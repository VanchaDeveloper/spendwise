import 'package:get_it/get_it.dart';
import 'package:spendwise/core/notifications/local_notification_service.dart';
import 'package:spendwise/core/notifications/notification_service.dart';
import 'package:spendwise/features/budget/data/datasources/budget_local_data_source.dart';
import 'package:spendwise/features/budget/data/repositories/budget_repository_impl.dart';
import 'package:spendwise/features/budget/domain/repositories/budget_repository.dart';
import 'package:spendwise/features/budget/domain/usecases/check_budget_threshold.dart';
import 'package:spendwise/features/budget/domain/usecases/get_budget.dart';
import 'package:spendwise/features/budget/domain/usecases/set_budget.dart';
import 'package:spendwise/features/budget/presentation/cubit/budget_cubit.dart';
import 'package:spendwise/features/expenses/data/datasources/expense_local_data_source.dart';
import 'package:spendwise/features/expenses/data/repositories/expense_repository_impl.dart';
import 'package:spendwise/features/expenses/domain/repositories/expense_repository.dart';
import 'package:spendwise/features/expenses/domain/usecases/add_expense.dart';
import 'package:spendwise/features/expenses/domain/usecases/delete_expense.dart';
import 'package:spendwise/features/expenses/domain/usecases/detect_recurring_expenses.dart';
import 'package:spendwise/features/expenses/domain/usecases/get_all_expenses.dart';
import 'package:spendwise/features/expenses/domain/usecases/get_expense_summary.dart';
import 'package:spendwise/features/expenses/domain/usecases/get_spending_insight.dart';
import 'package:spendwise/features/expenses/domain/usecases/update_expense.dart';
import 'package:spendwise/features/expenses/presentation/bloc/expense_bloc.dart';

final sl = GetIt.instance;

/// Wires up every dependency in the app.
///
/// Registration goes outside-in per feature: data source -> repository ->
/// use cases -> bloc/cubit, mirroring the direction dependencies actually
/// flow. Call this once, before [runApp].
Future<void> initDependencies() async {
  // ---- Core: notifications ----
  sl.registerLazySingleton<NotificationService>(() => LocalNotificationService());

  // ---- Expenses feature ----
  sl.registerFactory(
    () => ExpenseBloc(
      getAllExpenses: sl(),
      addExpense: sl(),
      updateExpense: sl(),
      deleteExpense: sl(),
      getExpenseSummary: sl(),
      getSpendingInsight: sl(),
      detectRecurringExpenses: sl(),
      getBudget: sl(),
      checkBudgetThreshold: sl(),
      notificationService: sl(),
    ),
  );

  sl.registerLazySingleton(() => GetAllExpenses(sl()));
  sl.registerLazySingleton(() => AddExpense(sl()));
  sl.registerLazySingleton(() => UpdateExpense(sl()));
  sl.registerLazySingleton(() => DeleteExpense(sl()));
  sl.registerLazySingleton(() => GetExpenseSummary(sl()));
  sl.registerLazySingleton(() => GetSpendingInsight(sl()));
  sl.registerLazySingleton(() => DetectRecurringExpenses(sl()));

  sl.registerLazySingleton<ExpenseRepository>(() => ExpenseRepositoryImpl(sl()));
  sl.registerLazySingleton<ExpenseLocalDataSource>(() => ExpenseLocalDataSourceImpl());

  // ---- Budget feature ----
  sl.registerFactory(() => BudgetCubit(getBudget: sl(), setBudget: sl()));

  sl.registerLazySingleton(() => GetBudget(sl()));
  sl.registerLazySingleton(() => SetBudget(sl()));
  sl.registerLazySingleton(() => CheckBudgetThreshold(sl()));

  sl.registerLazySingleton<BudgetRepository>(() => BudgetRepositoryImpl(sl()));
  sl.registerLazySingleton<BudgetLocalDataSource>(() => BudgetLocalDataSourceImpl());
}
