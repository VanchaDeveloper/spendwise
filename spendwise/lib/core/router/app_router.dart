import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:spendwise/core/di/injection_container.dart';
import 'package:spendwise/features/budget/presentation/cubit/budget_cubit.dart';
import 'package:spendwise/features/budget/presentation/pages/budget_settings_page.dart';
import 'package:spendwise/features/expenses/domain/entities/expense.dart';
import 'package:spendwise/features/expenses/presentation/pages/add_edit_expense_page.dart';
import 'package:spendwise/features/expenses/presentation/pages/home_page.dart';
import 'package:spendwise/features/expenses/presentation/pages/statistics_page.dart';
import 'package:spendwise/features/expenses/presentation/pages/subscriptions_page.dart';

final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const HomePage(),
    ),
    GoRoute(
      path: '/add',
      builder: (context, state) => const AddEditExpensePage(),
    ),
    GoRoute(
      path: '/edit/:id',
      builder: (context, state) {
        final expense = state.extra as Expense?;
        return AddEditExpensePage(editingExpense: expense);
      },
    ),
    GoRoute(
      path: '/statistics',
      builder: (context, state) => const StatisticsPage(),
    ),
    GoRoute(
      path: '/subscriptions',
      builder: (context, state) => const SubscriptionsPage(),
    ),
    GoRoute(
      path: '/budget',
      builder: (context, state) => BlocProvider<BudgetCubit>(
        create: (_) => sl<BudgetCubit>(),
        child: const BudgetSettingsPage(),
      ),
    ),
  ],
);
