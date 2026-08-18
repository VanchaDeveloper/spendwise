import 'package:flutter/material.dart';
import 'package:spendwise/core/constants/app_colors.dart';

class RecurringSummaryRow extends StatelessWidget {
  const RecurringSummaryRow({super.key, required this.count, required this.onTap});

  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.line),
        ),
        child: Row(
          children: [
            const Icon(Icons.autorenew_rounded, color: AppColors.cyan, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                '$count recurring charge${count == 1 ? '' : 's'} detected',
                style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: AppColors.textFaint, size: 20),
          ],
        ),
      ),
    );
  }
}
