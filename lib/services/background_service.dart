import 'package:workmanager/workmanager.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/expense.dart';
import '../models/category.dart';
import 'notification_service.dart';

@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    await Hive.initFlutter();
    if (!Hive.isAdapterRegistered(0)) Hive.registerAdapter(ExpenseAdapter());
    if (!Hive.isAdapterRegistered(1)) Hive.registerAdapter(CategoryAdapter());

    final expenseBox = await Hive.openBox<Expense>('expenses');

    if (task == 'dailyCleanup') {
      await expenseBox.clear();
      return true;
    } else if (task == 'dailyNotification') {
      final now = DateTime.now();
      final total = expenseBox.values
          .where(
            (e) =>
                e.date.year == now.year &&
                e.date.month == now.month &&
                e.date.day == now.day,
          )
          .fold(0.0, (sum, e) => sum + e.amount);

      await NotificationService.init();
      await NotificationService.scheduleDailySummary(total);
      return true;
    }
    return true;
  });
}

class BackgroundService {
  static Future<void> init() async {
    await Workmanager().initialize(callbackDispatcher);
  }

  static Future<void> scheduleTasks() async {
    await Workmanager().registerPeriodicTask(
      "1",
      "dailyCleanup",
      frequency: const Duration(hours: 24),
      initialDelay: _calculateDelayUntilMidnight(),
    );

    await Workmanager().registerPeriodicTask(
      "2",
      "dailyNotification",
      frequency: const Duration(hours: 24),
      initialDelay: _calculateDelayUntilTime(21, 0), // 9:00 PM
    );
  }

  static Duration _calculateDelayUntilMidnight() {
    final now = DateTime.now();
    final tomorrow = DateTime(now.year, now.month, now.day + 1);
    return tomorrow.difference(now);
  }

  static Duration _calculateDelayUntilTime(int hour, int minute) {
    final now = DateTime.now();
    var scheduled = DateTime(now.year, now.month, now.day, hour, minute);
    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    return scheduled.difference(now);
  }
}
