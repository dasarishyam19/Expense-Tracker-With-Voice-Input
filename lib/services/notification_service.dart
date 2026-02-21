import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;
import 'package:flutter_timezone/flutter_timezone.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  static Future<void> init() async {
    try {
      tz.initializeTimeZones();
      final dynamic tzInfo = await FlutterTimezone.getLocalTimezone();
      final String timeZoneName = tzInfo is String ? tzInfo : tzInfo.toString();
      tz.setLocalLocation(tz.getLocation(timeZoneName));

      const AndroidInitializationSettings initializationSettingsAndroid =
          AndroidInitializationSettings('@mipmap/ic_launcher');
      const DarwinInitializationSettings initializationSettingsIOS =
          DarwinInitializationSettings();

      const InitializationSettings initializationSettings =
          InitializationSettings(
            android: initializationSettingsAndroid,
            iOS: initializationSettingsIOS,
          );

      await _notificationsPlugin.initialize(settings: initializationSettings);
    } catch (e) {
      debugPrint("Notification initialization error: $e");
    }
  }

  static Future<void> scheduleDailySummary(double amount) async {
    try {
      await _notificationsPlugin.zonedSchedule(
        id: 0,
        title: 'Daily Spending Summary',
        body: 'You spent ₹${amount.toStringAsFixed(2)} today. Keep it up!',
        scheduledDate: _nextInstanceOfTime(21, 0), // 9:00 PM
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            'daily_summary_channel',
            'Daily Summary',
            importance: Importance.max,
            priority: Priority.high,
          ),
          iOS: DarwinNotificationDetails(),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      );
    } catch (e) {
      debugPrint("Could not schedule summary: $e");
    }
  }

  static Future<void> showBudgetAlert(String category, double limit) async {
    try {
      await _notificationsPlugin.show(
        id: 1,
        title: 'Budget Exceeded!',
        body:
            'You have crossed your limit for $category (₹${limit.toStringAsFixed(0)}).',
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            'budget_alerts_channel',
            'Budget Alerts',
            importance: Importance.max,
            priority: Priority.high,
            playSound: true,
          ),
          iOS: DarwinNotificationDetails(),
        ),
      );
    } catch (e) {
      debugPrint("Budget Alert Error: $e");
    }
  }

  static tz.TZDateTime _nextInstanceOfTime(int hour, int minute) {
    final tz.TZDateTime now = tz.TZDateTime.now(tz.local);
    tz.TZDateTime scheduledDate = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }
    return scheduledDate;
  }
}
