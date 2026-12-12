import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_uas_kelompok_2/core/services/preferences_service.dart';
import 'package:project_uas_kelompok_2/viewmodels/theme_viewmodel.dart';

void main(){
  group('ThemeViewModel & State Management Test',(){
    setUp(() async {
      SharedPreferences.setMockInitialValues({});
    });
    test('Default theme mode adalah ThemeMode.system', () async {
      final service = PreferencesService();
      final viewModel = ThemeViewModel(service);
      await viewModel.loadTheme();

      expect(viewModel.themeMode, ThemeMode.system);
    });

    test('Mengubah tema ke mode dark mode memperbarui state dan menyimpan', () async {
      final service = PreferencesService();
      final viewModel = ThemeViewModel(service);
      await viewModel.setThemeMode(ThemeMode.dark);

      expect(viewModel.themeMode, ThemeMode.dark);
      expect(viewModel.isDarkMode, isTrue);

      final savedMode = await service.getThemeMode();
      expect(savedMode, ThemeMode.dark);
    });
  });
}