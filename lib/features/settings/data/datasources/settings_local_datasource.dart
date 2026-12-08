import 'package:hive/hive.dart';
import 'package:lumina/core/database/hive_client.dart';

class SettingsLocalDataSource {
  static const currencyKey = 'selected_currency';
  static const languageKey = 'selected_language';
  static const themeKey = 'selected_theme_mode';

  Future<Box<dynamic>> _openBox() async {
    if (Hive.isBoxOpen(HiveClient.settingsBox)) {
      return Hive.box(HiveClient.settingsBox);
    }
    return Hive.openBox(HiveClient.settingsBox);
  }

  Future<String?> readCurrency() async {
    final box = await _openBox();
    final raw = box.get(currencyKey);
    return raw is String ? raw : null;
  }

  Future<void> writeCurrency(String currencyName) async {
    final box = await _openBox();
    await box.put(currencyKey, currencyName);
  }

  Future<String?> readLanguageCode() async {
    final box = await _openBox();
    final raw = box.get(languageKey);
    return raw is String ? raw : null;
  }

  Future<void> writeLanguageCode(String code) async {
    final box = await _openBox();
    await box.put(languageKey, code);
  }

  Future<String?> readThemeMode() async {
    final box = await _openBox();
    final raw = box.get(themeKey);
    return raw is String ? raw : null;
  }

  Future<void> writeThemeMode(String modeValue) async {
    final box = await _openBox();
    await box.put(themeKey, modeValue);
  }
}
