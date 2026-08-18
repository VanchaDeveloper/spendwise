import 'package:shared_preferences/shared_preferences.dart';
import 'package:spendwise/core/error/exceptions.dart';

/// Persists the budget limit and notification bookkeeping as simple
/// key-value pairs.
///
/// This is intentionally a different storage mechanism than the expense
/// list (which is a JSON file) — a single scalar setting is exactly what
/// [SharedPreferences] is for, and mixing storage strategies per feature
/// (instead of forcing everything through one data source) is a normal,
/// deliberate choice in a modular app.
abstract class BudgetLocalDataSource {
  Future<double> getMonthlyLimit();
  Future<void> setMonthlyLimit(double value);
  Future<Set<String>> getNotifiedThresholds();
  Future<void> saveNotifiedThresholds(Set<String> thresholds);
}

class BudgetLocalDataSourceImpl implements BudgetLocalDataSource {
  static const _limitKey = 'spendwise_monthly_budget_limit';
  static const _notifiedKey = 'spendwise_notified_thresholds';

  @override
  Future<double> getMonthlyLimit() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getDouble(_limitKey) ?? 0;
    } catch (_) {
      throw const CacheException('Could not read your budget from local storage.');
    }
  }

  @override
  Future<void> setMonthlyLimit(double value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setDouble(_limitKey, value);
    } catch (_) {
      throw const CacheException('Could not save your budget to local storage.');
    }
  }

  @override
  Future<Set<String>> getNotifiedThresholds() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return (prefs.getStringList(_notifiedKey) ?? const <String>[]).toSet();
    } catch (_) {
      throw const CacheException('Could not read notification history from local storage.');
    }
  }

  @override
  Future<void> saveNotifiedThresholds(Set<String> thresholds) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_notifiedKey, thresholds.toList());
    } catch (_) {
      throw const CacheException('Could not save notification history to local storage.');
    }
  }
}
