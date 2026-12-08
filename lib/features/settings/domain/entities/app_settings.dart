import 'package:flutter/material.dart';
import 'package:lumina/core/enums/app_currency.dart';

class AppSettings {
  const AppSettings({
    required this.currency,
    required this.languageCode,
    required this.themeMode,
  });

  final AppCurrency currency;
  final String languageCode;
  final ThemeMode themeMode;

  AppSettings copyWith({
    AppCurrency? currency,
    String? languageCode,
    ThemeMode? themeMode,
  }) {
    return AppSettings(
      currency: currency ?? this.currency,
      languageCode: languageCode ?? this.languageCode,
      themeMode: themeMode ?? this.themeMode,
    );
  }
}
