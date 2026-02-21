import 'dart:math';
import 'package:flutter/foundation.dart';
import '../utils/financial_data.dart';

class FinanceTipsService extends ChangeNotifier {
  String _currentTip = FinancialData.dailyTips[0];

  String get currentTip => _currentTip;

  void rotateTip() {
    final random = Random();
    _currentTip =
        FinancialData.dailyTips[random.nextInt(FinancialData.dailyTips.length)];
    notifyListeners();
  }

  // Optionally set tip based on day of month to keep it stable for 24 hours
  void updateDailyTip() {
    final day = DateTime.now().day;
    _currentTip = FinancialData.dailyTips[day % FinancialData.dailyTips.length];
    notifyListeners();
  }
}
