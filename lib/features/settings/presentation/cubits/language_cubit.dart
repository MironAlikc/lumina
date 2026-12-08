import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lumina/features/settings/data/repositories/settings_repository_impl.dart';
import 'package:lumina/features/settings/domain/usecases/settings_usecases.dart';

class LanguageCubit extends Cubit<Locale> {
  LanguageCubit({
    GetSettingsUseCase? getSettings,
    SaveLanguageUseCase? saveLanguage,
  })  : _getSettings = getSettings,
        _saveLanguage = saveLanguage,
        super(Locale(SettingsRepositoryImpl.resolveDeviceLanguage()));

  static const supportedCodes = SettingsRepositoryImpl.supportedLanguages;

  final GetSettingsUseCase? _getSettings;
  final SaveLanguageUseCase? _saveLanguage;

  static bool isSupported(String code) =>
      SettingsRepositoryImpl.isLanguageSupported(code);

  Future<void> hydrate() async {
    try {
      final useCase = _getSettings;
      if (useCase == null) return;
      final settings = await useCase();
      if (isSupported(settings.languageCode) &&
          state.languageCode != settings.languageCode) {
        emit(Locale(settings.languageCode));
      }
    } catch (e, st) {
      debugPrint('Error loading saved language: $e\n$st');
    }
  }

  Future<void> changeLanguage(String code) async {
    if (!isSupported(code) || state.languageCode == code) return;
    try {
      await _saveLanguage?.call(code);
      emit(Locale(code));
    } catch (e, st) {
      debugPrint('Error saving language preference: $e\n$st');
    }
  }
}
