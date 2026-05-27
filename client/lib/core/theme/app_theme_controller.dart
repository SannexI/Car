import 'package:flutter/material.dart';

import 'app_theme_mode_mapper.dart';

class AppThemeController extends ChangeNotifier {
  AppThemeController._();

  static final AppThemeController instance = AppThemeController._();

  String _themeModeValue = 'dark';

  String get themeModeValue => _themeModeValue;

  ThemeMode get themeMode {
    return AppThemeModeMapper.toMaterialThemeMode(_themeModeValue);
  }

  bool get isDarkMode => _themeModeValue == 'dark';

  void setThemeMode(String value) {
    final normalized = _normalizeThemeMode(value);

    if (_themeModeValue == normalized) {
      return;
    }

    _themeModeValue = normalized;
    notifyListeners();
  }

  void resetToDefault() {
    setThemeMode('dark');
  }

  String _normalizeThemeMode(String value) {
    switch (value.toLowerCase().trim()) {
      case 'system':
        return 'system';
      case 'light':
        return 'light';
      case 'dark':
      default:
        return 'dark';
    }
  }
}