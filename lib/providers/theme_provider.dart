import 'package:flutter/material.dart';

import '../services/storage_service.dart';

class ThemeProvider extends ChangeNotifier {
  final StorageService _storageService;

  ThemeProvider(
    this._storageService,
  );

  ThemeMode _themeMode = ThemeMode.light;

  ThemeMode get themeMode => _themeMode;

  bool get isDarkMode {
    return _themeMode == ThemeMode.dark;
  }

  bool get isLightMode {
    return _themeMode == ThemeMode.light;
  }

  bool get isSystemMode {
    return _themeMode == ThemeMode.system;
  }

  Future<void> loadTheme() async {
    try {
      final saved =
          await _storageService.loadThemeMode();

      switch (saved) {
        case 'dark':
          _themeMode = ThemeMode.dark;
          break;

        case 'system':
          _themeMode = ThemeMode.system;
          break;

        case 'light':
        default:
          _themeMode = ThemeMode.light;
          break;
      }
    } catch (_) {
      _themeMode = ThemeMode.light;
    }

    notifyListeners();
  }

  Future<void> setThemeMode(
    ThemeMode mode,
  ) async {
    _themeMode = mode;

    notifyListeners();

    await _storageService.saveThemeMode(
      mode.name,
    );
  }

  Future<void> toggleTheme() async {
    if (_themeMode == ThemeMode.dark) {
      await setThemeMode(
        ThemeMode.light,
      );
    } else {
      await setThemeMode(
        ThemeMode.dark,
      );
    }
  }

  Future<void> toggle() async {
    await toggleTheme();
  }

  Future<void> useSystemTheme() async {
    await setThemeMode(
      ThemeMode.system,
    );
  }
}