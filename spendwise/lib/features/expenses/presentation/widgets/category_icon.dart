import 'package:flutter/material.dart';
import 'package:spendwise/core/constants/app_colors.dart';
import 'package:spendwise/features/expenses/domain/entities/expense_category.dart';

/// Maps each [ExpenseCategory] to an icon and color.
///
/// This mapping is deliberately kept out of the domain entity - icons are a
/// UI concern, and the domain layer should stay Flutter-free.
extension CategoryVisuals on ExpenseCategory {
  IconData get icon {
    switch (this) {
      case ExpenseCategory.food:
        return Icons.restaurant_rounded;
      case ExpenseCategory.transport:
        return Icons.directions_car_rounded;
      case ExpenseCategory.shopping:
        return Icons.shopping_bag_rounded;
      case ExpenseCategory.entertainment:
        return Icons.movie_rounded;
      case ExpenseCategory.health:
        return Icons.favorite_rounded;
      case ExpenseCategory.bills:
        return Icons.receipt_long_rounded;
      case ExpenseCategory.education:
        return Icons.school_rounded;
      case ExpenseCategory.other:
        return Icons.category_rounded;
    }
  }

  Color get color {
    switch (this) {
      case ExpenseCategory.food:
        return const Color(0xFFFF9F5B);
      case ExpenseCategory.transport:
        return AppColors.blue;
      case ExpenseCategory.shopping:
        return AppColors.violet;
      case ExpenseCategory.entertainment:
        return const Color(0xFFE85D9E);
      case ExpenseCategory.health:
        return AppColors.red;
      case ExpenseCategory.bills:
        return const Color(0xFFE8C15B);
      case ExpenseCategory.education:
        return AppColors.cyan;
      case ExpenseCategory.other:
        return AppColors.textFaint;
    }
  }
}

class CategoryIcon extends StatelessWidget {
  const CategoryIcon({super.key, required this.category, this.size = 44});

  final ExpenseCategory category;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: category.color.withOpacity(0.16),
        borderRadius: BorderRadius.circular(size * 0.32),
      ),
      child: Icon(category.icon, color: category.color, size: size * 0.5),
    );
  }
}
