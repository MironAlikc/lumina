import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lumina/features/settings/domain/usecases/settings_usecases.dart';

class ThemeCubit extends Cubit<ThemeMode> {
  ThemeCubit({
    GetSettingsUseCase? getSettings,
    SaveThemeModeUseCase? saveThemeMode,
  })  : _getSettings = getSettings,
        _saveThemeMode = saveThemeMode,
        super(ThemeMode.system);

  final GetSettingsUseCase? _getSettings;
  final SaveThemeModeUseCase? _saveThemeMode;

  Future<void> hydrate() async {
    try {
      final useCase = _getSettings;
      if (useCase == null) return;
      final settings = await useCase();
      if (state != settings.themeMode) {
        emit(settings.themeMode);
      }
    } catch (e, st) {
      debugPrint('Error loading saved theme: $e\n$st');
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (state == mode) return;
    try {
      await _saveThemeMode?.call(mode);
      emit(mode);
    } catch (e, st) {
      debugPrint('Error saving theme preference: $e\n$st');
    }
  }

  Future<void> toggleTheme() async {
    final next = state == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    await setThemeMode(next);
  }
}
