import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:spendwise/core/constants/app_colors.dart';
import 'package:spendwise/features/budget/presentation/cubit/budget_cubit.dart';
import 'package:spendwise/features/budget/presentation/cubit/budget_state.dart';
import 'package:spendwise/features/expenses/presentation/bloc/expense_bloc.dart';
import 'package:spendwise/features/expenses/presentation/bloc/expense_event.dart';

class BudgetSettingsPage extends StatefulWidget {
  const BudgetSettingsPage({super.key});

  @override
  State<BudgetSettingsPage> createState() => _BudgetSettingsPageState();
}

class _BudgetSettingsPageState extends State<BudgetSettingsPage> {
  final _formKey = GlobalKey<FormState>();
  final _controller = TextEditingController();
  bool _prefilled = false;

  @override
  void initState() {
    super.initState();
    context.read<BudgetCubit>().loadBudget();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Monthly budget')),
      body: BlocConsumer<BudgetCubit, BudgetState>(
        listener: (context, state) {
          if (!_prefilled && state.status == BudgetStatus.loaded && state.monthlyLimit > 0) {
            _prefilled = true;
            _controller.text = state.monthlyLimit.toStringAsFixed(0);
          }
          if (state.status == BudgetStatus.saved) {
            // The home screen's ExpenseBloc already holds a budget figure
            // for its progress bar — refresh it so the new limit shows up
            // without waiting for the next natural reload.
            context.read<ExpenseBloc>().add(const LoadExpenses());
            context.pop();
          }
          if (state.status == BudgetStatus.failure && state.errorMessage != null) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(state.errorMessage!)));
          }
        },
        builder: (context, state) {
          return Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
              children: [
                const Text(
                  "Set a monthly spending limit and we'll let you know as you "
                  'approach it and if you go over.',
                  style: TextStyle(color: AppColors.textDim, fontSize: 13.5),
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _controller,
                  decoration: const InputDecoration(labelText: 'Monthly budget', prefixText: '₹ '),
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  validator: (value) {
                    final parsed = double.tryParse(value?.trim() ?? '');
                    if (parsed == null || parsed <= 0) return 'Enter a valid amount.';
                    return null;
                  },
                ),
                const SizedBox(height: 28),
                FilledButton(
                  onPressed: state.status == BudgetStatus.saving
                      ? null
                      : () {
                          if (!_formKey.currentState!.validate()) return;
                          final amount = double.parse(_controller.text.trim());
                          context.read<BudgetCubit>().saveBudget(amount);
                        },
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.violet,
                    minimumSize: const Size.fromHeight(50),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Text(state.status == BudgetStatus.saving ? 'Saving...' : 'Save budget'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
