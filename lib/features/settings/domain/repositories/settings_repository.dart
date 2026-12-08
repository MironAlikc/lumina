import 'package:flutter/material.dart';
import 'package:lumina/core/enums/app_currency.dart';
import 'package:lumina/features/settings/domain/entities/app_settings.dart';

abstract interface class ISettingsRepository {
  Future<AppSettings> loadSettings();
  Future<void> saveCurrency(AppCurrency currency);
  Future<void> saveLanguageCode(String code);
  Future<void> saveThemeMode(ThemeMode mode);
}
