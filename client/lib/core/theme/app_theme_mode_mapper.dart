import 'package:flutter/material.dart';

class AppThemeModeMapper {
  const AppThemeModeMapper._();

  static ThemeMode toMaterialThemeMode(String value) {
    switch (value.toLowerCase().trim()) {
      case 'system':
        return ThemeMode.system;
      case 'light':
        return ThemeMode.light;
      case 'dark':
      default:
        return ThemeMode.dark;
    }
  }

  static String fromMaterialThemeMode(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.system:
        return 'system';
      case ThemeMode.light:
        return 'light';
      case ThemeMode.dark:
        return 'dark';
    }
  }

  static String toApiThemeMode(String value) {
    switch (value.toLowerCase().trim()) {
      case 'system':
        return 'SYSTEM';
      case 'light':
        return 'LIGHT';
      case 'dark':
      default:
        return 'DARK';
    }
  }

  static String fromApiThemeMode(dynamic value) {
    final normalized = value?.toString().trim().toUpperCase();

    switch (normalized) {
      case 'SYSTEM':
        return 'system';
      case 'LIGHT':
        return 'light';
      case 'DARK':
      default:
        return 'dark';
    }
  }
}