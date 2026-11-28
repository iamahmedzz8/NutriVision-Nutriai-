import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nutrivision/core/services/prefs_service.dart';

class ThemeCubit extends Cubit<ThemeMode> {
  ThemeCubit() : super(ThemeMode.system);

  Future<void> loadTheme() async {
    final savedTheme = PrefsService.themeMode;

    switch (savedTheme) {
      case 'dark':
        emit(ThemeMode.dark);
      case 'light':
        emit(ThemeMode.light);
      default:
        emit(ThemeMode.system);
    }
  }

  Future<void> toggleTheme() async {
    final newTheme = state == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;

    emit(newTheme);
    await _saveTheme(newTheme);
  }

  Future<void> setDarkMode() async {
    emit(ThemeMode.dark);
    await _saveTheme(ThemeMode.dark);
  }

  Future<void> setLightMode() async {
    emit(ThemeMode.light);
    await _saveTheme(ThemeMode.light);
  }

  Future<void> setSystemMode() async {
    emit(ThemeMode.system);
    await _saveTheme(ThemeMode.system);
  }

  Future<void> _saveTheme(ThemeMode mode) {
    return PrefsService.setThemeMode(mode.name);
  }
}
