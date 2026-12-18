import 'package:flutter/material.dart';
import 'package:lumina/core/enums/app_currency.dart';
import 'package:lumina/features/settings/domain/entities/app_settings.dart';
import 'package:lumina/features/settings/domain/repositories/settings_repository.dart';

class GetSettingsUseCase {
  const GetSettingsUseCase(this._repository);

  final ISettingsRepository _repository;

  Future<AppSettings> call() => _repository.loadSettings();
}

class SaveCurrencyUseCase {
  const SaveCurrencyUseCase(this._repository);

  final ISettingsRepository _repository;

  Future<void> call(AppCurrency currency) => _repository.saveCurrency(currency);
}

class SaveLanguageUseCase {
  const SaveLanguageUseCase(this._repository);

  final ISettingsRepository _repository;

  Future<void> call(String code) => _repository.saveLanguageCode(code);
}

class SaveThemeModeUseCase {
  const SaveThemeModeUseCase(this._repository);

  final ISettingsRepository _repository;

  Future<void> call(ThemeMode mode) => _repository.saveThemeMode(mode);
}
