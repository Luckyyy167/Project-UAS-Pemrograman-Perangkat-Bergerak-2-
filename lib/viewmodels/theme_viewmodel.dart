import 'package:flutter/material.dart';
import '../core/services/preferences_service.dart';

class ThemeViewModel extends ChangeNotifier {
  final PreferencesService _preferencesService;
  ThemeMode _themeMode = ThemeMode.system;


  ThemeViewModel(this._preferencesService) {
    loadTheme();
  }

  ThemeMode get themeMode => _themeMode;
  bool get isDarkMode => _themeMode == ThemeMode.dark;

  Future<void> loadTheme() async {
    _themeMode = await _preferencesService.getThemeMode();
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) return;
    _themeMode = mode;
    await _preferencesService.saveThemeMode(mode);
    notifyListeners();
  }

  Future<void> toggleTheme(bool isDark) async {
    await setThemeMode(isDark ? ThemeMode.dark : ThemeMode.light);
  }
}