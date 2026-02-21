import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/expense.dart';

class ExpenseService extends ChangeNotifier {
  static const String boxName = 'expenses';
  late Box<Expense> _box;

  List<Expense> get expenses => _box.values.toList().cast<Expense>();

  Future<void> init() async {
    _box = await Hive.openBox<Expense>(boxName);
    notifyListeners();
  }

  Future<void> addExpense(Expense expense) async {
    await _box.add(expense);
    notifyListeners();
  }

  Future<void> deleteExpense(Expense expense) async {
    await expense.delete();
    notifyListeners();
  }

  Future<void> deleteExpenses(List<String> ids) async {
    for (var id in ids) {
      final expense = _box.values.firstWhere((e) => e.id == id);
      await expense.delete();
    }
    notifyListeners();
  }

  Future<void> clearAllExpenses() async {
    await _box.clear();
    notifyListeners();
  }
}
