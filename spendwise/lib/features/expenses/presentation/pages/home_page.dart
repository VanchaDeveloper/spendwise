import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:spendwise/core/constants/app_colors.dart';
import 'package:spendwise/features/expenses/domain/entities/expense_summary.dart';
import 'package:spendwise/features/expenses/domain/entities/spending_insight.dart';
import 'package:spendwise/features/expenses/presentation/bloc/expense_bloc.dart';
import 'package:spendwise/features/expenses/presentation/bloc/expense_event.dart';
import 'package:spendwise/features/expenses/presentation/bloc/expense_state.dart';
import 'package:spendwise/features/expenses/presentation/widgets/budget_progress_bar.dart';
import 'package:spendwise/features/expenses/presentation/widgets/empty_state.dart';
import 'package:spendwise/features/expenses/presentation/widgets/expense_card.dart';
import 'package:spendwise/features/expenses/presentation/widgets/expense_list_shimmer.dart';
import 'package:spendwise/features/expenses/presentation/widgets/recurring_summary_row.dart';
import 'package:spendwise/features/expenses/presentation/widgets/spending_insight_banner.dart';
import 'package:spendwise/features/expenses/presentation/widgets/spending_summary_card.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  void initState() {
    super.initState();
    context.read<ExpenseBloc>().add(const LoadExpenses());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('SpendWise'),
        actions: [
          IconButton(
            icon: const Icon(Icons.account_balance_wallet_outlined),
            tooltip: 'Budget',
            onPressed: () => context.push('/budget'),
          ),
          IconButton(
            icon: const Icon(Icons.bar_chart_rounded),
            tooltip: 'Statistics',
            onPressed: () => context.push('/statistics'),
          ),
          const SizedBox(width: 4),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/add'),
        child: const Icon(Icons.add_rounded),
      ).animate().scale(delay: 200.ms, duration: 250.ms),
      body: BlocConsumer<ExpenseBloc, ExpenseState>(
        listener: (context, state) {
          if (state.status == ExpenseStatus.failure && state.errorMessage != null) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(state.errorMessage!)));
          }
        },
        builder: (context, state) {
          final isFirstLoad = state.status == ExpenseStatus.loading && state.expenses.isEmpty;
          final showList = !isFirstLoad && !state.isEmpty;
          final showInsight = !isFirstLoad &&
              state.insight != null &&
              state.insight!.trend != InsightTrend.insufficientData;

          return RefreshIndicator(
            onRefresh: () async => context.read<ExpenseBloc>().add(const LoadExpenses()),
            child: CustomScrollView(
              slivers: [
                // Header content (summary card, budget bar, insight banner,
                // subscriptions row, section label) is fixed in size and
                // small, so it's built eagerly as a single sliver box.
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (isFirstLoad)
                          Container(
                            height: 140,
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(20),
                            ),
                          )
                        else if (state.summary != null)
                          SpendingSummaryCard(
                            summary: state.summary ?? ExpenseSummary.empty(),
                            month: state.selectedMonth ?? DateTime.now(),
                          ).animate().fadeIn(duration: 350.ms),
                        if (!isFirstLoad && state.budgetLimit > 0) ...[
                          const SizedBox(height: 16),
                          BudgetProgressBar(
                            spent: state.summary?.total ?? 0,
                            limit: state.budgetLimit,
                          ),
                        ],
                        if (showInsight) ...[
                          const SizedBox(height: 16),
                          SpendingInsightBanner(insight: state.insight!),
                        ],
                        if (!isFirstLoad && state.recurringExpenses.isNotEmpty) ...[
                          const SizedBox(height: 16),
                          RecurringSummaryRow(
                            count: state.recurringExpenses.length,
                            onTap: () => context.push('/subscriptions'),
                          ),
                        ],
                        const SizedBox(height: 26),
                        const Text(
                          'Recent',
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 14),
                        if (isFirstLoad) const ExpenseListShimmer(),
                        if (!isFirstLoad && state.isEmpty) const EmptyState(),
                      ],
                    ),
                  ),
                ),

                // The expense list is the only part of this screen that can
                // grow without bound, so it's the only part built lazily:
                // each ExpenseCard is created on demand as it scrolls into
                // view (SliverChildBuilderDelegate never builds off-screen
                // items), and each card sits in its own RepaintBoundary so
                // scrolling or dismissing one card doesn't force its
                // neighbours to repaint.
                if (showList)
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          if (index.isOdd) return const SizedBox(height: 12);

                          final expenseIndex = index ~/ 2;
                          final expense = state.expenses[expenseIndex];
                          final staggerIndex = expenseIndex < 8 ? expenseIndex : 8;

                          return RepaintBoundary(
                            child: ExpenseCard(
                              key: ValueKey(expense.id),
                              expense: expense,
                              onTap: () => context.push('/edit/${expense.id}', extra: expense),
                              onDismissed: () => context
                                  .read<ExpenseBloc>()
                                  .add(DeleteExpenseRequested(expense.id)),
                            ),
                          )
                              .animate()
                              .fadeIn(
                                duration: 200.ms,
                                delay: Duration(milliseconds: 30 * staggerIndex),
                              )
                              .slideY(begin: 0.04, end: 0);
                        },
                        childCount: state.expenses.length * 2 - 1,
                      ),
                    ),
                  )
                else
                  const SliverToBoxAdapter(child: SizedBox(height: 80)),
              ],
            ),
          );
        },
      ),
    );
  }
}
