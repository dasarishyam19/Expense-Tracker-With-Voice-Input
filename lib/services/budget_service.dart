import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/budget.dart';
import 'expense_service.dart';
import 'notification_service.dart';
import 'tts_service.dart';

class BudgetService extends ChangeNotifier {
  static const String boxName = 'budgets';
  late Box<Budget> _box;
  final ExpenseService _expenseService;

  BudgetService(this._expenseService);

  List<Budget> get budgets => _box.values.toList().cast<Budget>();

  Future<void> init() async {
    _box = await Hive.openBox<Budget>(boxName);
    _expenseService.addListener(_onExpensesChanged);
    notifyListeners();
  }

  void _onExpensesChanged() {
    // We could check all budgets, but that might be expensive.
    // However, it's local data and usually just a few budgets.
    for (var budget in budgets) {
      if (budget.isEnabled) {
        checkAndNotify(budget.category);
      }
    }
  }

  @override
  void dispose() {
    _expenseService.removeListener(_onExpensesChanged);
    super.dispose();
  }

  Future<void> setBudget(String category, double limit) async {
    final existingIndex = _box.values.toList().indexWhere(
      (b) => b.category == category,
    );

    if (existingIndex != -1) {
      final existing = _box.getAt(existingIndex)!;
      await _box.putAt(existingIndex, existing.copyWith(limit: limit));
    } else {
      await _box.add(Budget(category: category, limit: limit));
    }
    notifyListeners();
  }

  double getSpendingForCategory(String category, DateTime month) {
    return _expenseService.expenses
        .where(
          (e) =>
              e.category == category &&
              e.date.year == month.year &&
              e.date.month == month.month,
        )
        .fold(0, (sum, e) => sum + e.amount);
  }

  Future<void> checkAndNotify(String category) async {
    final budget = getBudgetForCategory(category);
    if (budget != null && budget.isEnabled) {
      final spent = getSpendingForCategory(category, DateTime.now());
      if (spent > budget.limit) {
        final message =
            "Attention: You've exceeded your budget limit for $category!";

        // Voice Alert
        await TtsService.speak(message);

        // Text Alert (Notification)
        await NotificationService.showBudgetAlert(category, budget.limit);
      }
    }
  }

  Budget? getBudgetForCategory(String category) {
    try {
      return _box.values.firstWhere((b) => b.category == category);
    } catch (_) {
      return null;
    }
  }

  Future<void> toggleBudget(String category, bool isEnabled) async {
    final existingIndex = _box.values.toList().indexWhere(
      (b) => b.category == category,
    );
    if (existingIndex != -1) {
      final existing = _box.getAt(existingIndex)!;
      await _box.putAt(existingIndex, existing.copyWith(isEnabled: isEnabled));
      notifyListeners();
    }
  }

  Future<void> clearAllBudgets() async {
    await _box.clear();
    notifyListeners();
  }
}
