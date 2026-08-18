/// The set of categories an expense can belong to.
///
/// Kept as a plain enum with no Flutter dependency - icons and colors for
/// each category are a presentation-layer concern, not a domain one.
enum ExpenseCategory {
  food,
  transport,
  shopping,
  entertainment,
  health,
  bills,
  education,
  other;

  String get label {
    switch (this) {
      case ExpenseCategory.food:
        return 'Food';
      case ExpenseCategory.transport:
        return 'Transport';
      case ExpenseCategory.shopping:
        return 'Shopping';
      case ExpenseCategory.entertainment:
        return 'Entertainment';
      case ExpenseCategory.health:
        return 'Health';
      case ExpenseCategory.bills:
        return 'Bills';
      case ExpenseCategory.education:
        return 'Education';
      case ExpenseCategory.other:
        return 'Other';
    }
  }
}
