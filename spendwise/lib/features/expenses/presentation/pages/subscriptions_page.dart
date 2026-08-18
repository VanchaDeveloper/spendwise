import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:spendwise/core/constants/app_colors.dart';
import 'package:spendwise/core/utils/currency_formatter.dart';
import 'package:spendwise/core/utils/date_formatter.dart';
import 'package:spendwise/features/expenses/presentation/bloc/expense_bloc.dart';
import 'package:spendwise/features/expenses/presentation/bloc/expense_state.dart';
import 'package:spendwise/features/expenses/presentation/widgets/category_icon.dart';

class SubscriptionsPage extends StatelessWidget {
  const SubscriptionsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Subscriptions')),
      body: BlocBuilder<ExpenseBloc, ExpenseState>(
        builder: (context, state) {
          final recurring = state.recurringExpenses;

          if (recurring.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Text(
                  'No recurring charges detected yet — we look for the same expense '
                  'showing up roughly every month.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.textFaint),
                ),
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(20),
            itemCount: recurring.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final item = recurring[index];
              return Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.line),
                ),
                child: Row(
                  children: [
                    CategoryIcon(category: item.category),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.title,
                            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            'Next expected ${DateFormatter.short(item.nextExpectedDate)} · '
                            '${item.occurrenceCount} charges seen',
                            style: const TextStyle(color: AppColors.textFaint, fontSize: 12.5),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      CurrencyFormatter.format(item.averageAmount),
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
