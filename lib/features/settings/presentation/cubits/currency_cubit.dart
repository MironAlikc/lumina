import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lumina/core/enums/app_currency.dart';
import 'package:lumina/features/settings/domain/usecases/settings_usecases.dart';

class CurrencyCubit extends Cubit<AppCurrency> {
  CurrencyCubit({
    GetSettingsUseCase? getSettings,
    SaveCurrencyUseCase? saveCurrency,
  })  : _getSettings = getSettings,
        _saveCurrency = saveCurrency,
        super(AppCurrency.uah);

  final GetSettingsUseCase? _getSettings;
  final SaveCurrencyUseCase? _saveCurrency;

  Future<void> hydrate() async {
    try {
      final useCase = _getSettings;
      if (useCase == null) return;
      final settings = await useCase();
      if (settings.currency != state) {
        emit(settings.currency);
      }
    } catch (e, st) {
      debugPrint('Error hydrating currency settings: $e\n$st');
    }
  }

  Future<void> changeCurrency(AppCurrency currency) async {
    if (currency == state) return;
    try {
      await _saveCurrency?.call(currency);
      emit(currency);
    } catch (e, st) {
      debugPrint('Error saving currency setting: $e\n$st');
    }
  }
}
