import 'package:intl/intl.dart';

class DateFormatter {
  const DateFormatter._();

  static String friendlyDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(date.year, date.month, date.day);
    final difference = today.difference(target).inDays;

    if (difference == 0) return 'Today';
    if (difference == 1) return 'Yesterday';
    if (difference < 7 && difference > 0) return DateFormat('EEEE').format(date);
    return DateFormat('d MMM yyyy').format(date);
  }

  static String monthLabel(DateTime date) => DateFormat('MMMM yyyy').format(date);

  static String short(DateTime date) => DateFormat('d MMM').format(date);
}
