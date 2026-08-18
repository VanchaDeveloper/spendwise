import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:spendwise/core/error/exceptions.dart';
import 'package:spendwise/features/expenses/data/models/expense_model.dart';

/// Persists expenses to a JSON file in the app's documents directory.
///
/// A single flat file is plenty for a personal expense list - it keeps the
/// data layer easy to read and test, with no native plugin surface beyond
/// [path_provider]. Swapping this for Drift/Isar/Hive later only means
/// writing a new class behind the same interface.
abstract class ExpenseLocalDataSource {
  Future<List<ExpenseModel>> getAllExpenses();
  Future<void> saveAllExpenses(List<ExpenseModel> expenses);
}

class ExpenseLocalDataSourceImpl implements ExpenseLocalDataSource {
  ExpenseLocalDataSourceImpl({this.fileName = 'spendwise_expenses.json'});

  final String fileName;
  File? _cachedFile;

  Future<File> get _file async {
    if (_cachedFile != null) return _cachedFile!;
    final directory = await getApplicationDocumentsDirectory();
    _cachedFile = File('${directory.path}/$fileName');
    return _cachedFile!;
  }

  @override
  Future<List<ExpenseModel>> getAllExpenses() async {
    try {
      final file = await _file;
      if (!await file.exists()) return [];

      final contents = await file.readAsString();
      if (contents.trim().isEmpty) return [];

      final decoded = jsonDecode(contents) as List<dynamic>;
      return decoded
          .map((item) => ExpenseModel.fromJson(item as Map<String, dynamic>))
          .toList();
    } on FormatException {
      throw const CacheException('Saved expense data was corrupted.');
    } catch (_) {
      throw const CacheException('Could not read expenses from local storage.');
    }
  }

  @override
  Future<void> saveAllExpenses(List<ExpenseModel> expenses) async {
    try {
      final file = await _file;
      final encoded = jsonEncode(expenses.map((e) => e.toJson()).toList());
      await file.writeAsString(encoded, flush: true);
    } catch (_) {
      throw const CacheException('Could not save expenses to local storage.');
    }
  }
}
