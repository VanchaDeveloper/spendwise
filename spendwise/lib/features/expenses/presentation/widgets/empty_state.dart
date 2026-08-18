import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:spendwise/core/constants/app_colors.dart';

class EmptyState extends StatelessWidget {
  const EmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 60),
        child: Column(
          children: [
            const Icon(Icons.savings_outlined, size: 48, color: AppColors.textFaint),
            const SizedBox(height: 16),
            const Text(
              'No expenses yet',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            const Text(
              'Tap + to log your first one.',
              style: TextStyle(color: AppColors.textFaint, fontSize: 13.5),
            ),
          ],
        ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.08, end: 0),
      ),
    );
  }
}
