import 'package:flutter/foundation.dart';
import 'package:lumina/l10n/app_localizations.dart';

@immutable
class Account {
  const Account({
    required this.id,
    required this.name,
    required this.balance,
    required this.iconCode,
    required this.colorValue,
  });

  final String id;
  final String name;
  final double balance;
  final String iconCode;
  final int colorValue;

  /// Built-in accounts are stored under the name they had in the language of
  /// that moment ('Cash', 'Готівка', 'Наличные'): show them in the current
  /// language until the user renames them.
  String localizedName(AppLocalizations loc) {
    final builtIn = _builtInName(loc);
    if (builtIn == null) return name;
    final isUntouched = AppLocalizations.supportedLocales
        .any((l) => _builtInName(lookupAppLocalizations(l)) == name.trim());
    return isUntouched ? builtIn : name;
  }

  String? _builtInName(AppLocalizations loc) => switch (id) {
        'acc_cash' => loc.accountNameCash,
        'acc_card' => loc.accountNameCard,
        _ => null,
      };

  Account copyWith({
    String? id,
    String? name,
    double? balance,
    String? iconCode,
    int? colorValue,
  }) {
    return Account(
      id: id ?? this.id,
      name: name ?? this.name,
      balance: balance ?? this.balance,
      iconCode: iconCode ?? this.iconCode,
      colorValue: colorValue ?? this.colorValue,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Account &&
        other.id == id &&
        other.name == name &&
        other.balance == balance &&
        other.iconCode == iconCode &&
        other.colorValue == colorValue;
  }

  @override
  int get hashCode => Object.hash(id, name, balance, iconCode, colorValue);
}
