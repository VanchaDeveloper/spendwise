import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:spendwise/core/di/injection_container.dart';
import 'package:spendwise/core/router/app_router.dart';
import 'package:spendwise/core/theme/app_theme.dart';
import 'package:spendwise/features/expenses/presentation/bloc/expense_bloc.dart';

class SpendWiseApp extends StatelessWidget {
  const SpendWiseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<ExpenseBloc>(),
      child: MaterialApp.router(
        title: 'SpendWise',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.dark,
        themeMode: ThemeMode.dark,
        routerConfig: appRouter,
      ),
    );
  }
}
