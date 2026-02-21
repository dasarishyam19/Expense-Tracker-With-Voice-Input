import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

class SettingsService extends ChangeNotifier {
  static const String boxName = 'settings';
  static const String themeKey = 'theme_mode';
  static const String authKey = 'requires_auth';

  late Box _box;

  ThemeMode _themeMode = ThemeMode.system;
  bool _biometricEnabled = false;

  ThemeMode get themeMode => _themeMode;
  bool get biometricEnabled => _biometricEnabled;

  Future<void> init() async {
    _box = await Hive.openBox(boxName);

    final String? savedTheme = _box.get(themeKey);
    if (savedTheme != null) {
      _themeMode = _parseThemeMode(savedTheme);
    }

    _biometricEnabled = _box.get(authKey, defaultValue: false);

    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    await _box.put(themeKey, mode.name);
    notifyListeners();
  }

  Future<void> setBiometricEnabled(bool enabled) async {
    _biometricEnabled = enabled;
    await _box.put(authKey, enabled);
    notifyListeners();
  }

  ThemeMode _parseThemeMode(String name) {
    return ThemeMode.values.firstWhere(
      (e) => e.name == name,
      orElse: () => ThemeMode.system,
    );
  }
}
