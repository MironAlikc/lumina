import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:lumina/core/enums/app_currency.dart';
import 'package:lumina/features/settings/data/datasources/settings_local_datasource.dart';
import 'package:lumina/features/settings/domain/entities/app_settings.dart';
import 'package:lumina/features/settings/domain/repositories/settings_repository.dart';

class SettingsRepositoryImpl implements ISettingsRepository {
  SettingsRepositoryImpl({SettingsLocalDataSource? localDataSource})
      : _local = localDataSource ?? SettingsLocalDataSource();

  static const supportedLanguages = ['uk', 'ru', 'en'];
  static const fallbackLanguage = 'uk';

  final SettingsLocalDataSource _local;

  static bool isLanguageSupported(String code) =>
      supportedLanguages.contains(code);

  static String resolveDeviceLanguage() {
    final code = PlatformDispatcher.instance.locale.languageCode;
    return isLanguageSupported(code) ? code : fallbackLanguage;
  }

  @override
  Future<AppSettings> loadSettings() async {
    final savedCurrency = await _local.readCurrency();
    final savedLang = await _local.readLanguageCode();
    final savedTheme = await _local.readThemeMode();

    final currency = AppCurrency.fromStored(savedCurrency);
    final languageCode = (savedLang != null && isLanguageSupported(savedLang))
        ? savedLang
        : resolveDeviceLanguage();
    final themeMode = switch (savedTheme) {
      'dark' => ThemeMode.dark,
      'light' => ThemeMode.light,
      _ => ThemeMode.system,
    };

    return AppSettings(
      currency: currency,
      languageCode: languageCode,
      themeMode: themeMode,
    );
  }

  @override
  Future<void> saveCurrency(AppCurrency currency) {
    return _local.writeCurrency(currency.name);
  }

  @override
  Future<void> saveLanguageCode(String code) {
    return _local.writeLanguageCode(code);
  }

  @override
  Future<void> saveThemeMode(ThemeMode mode) {
    final value = switch (mode) {
      ThemeMode.dark => 'dark',
      ThemeMode.light => 'light',
      ThemeMode.system => 'system',
    };
    return _local.writeThemeMode(value);
  }
}
