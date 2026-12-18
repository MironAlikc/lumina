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
    this.isSynced = false,
  });

  final String id;
  final String name;
  final double balance;
  final String iconCode;
  final int colorValue;
  final bool isSynced;

  /// Built-in accounts are created with English names ('Cash', 'Card');
  /// show them in the user's language until the user renames them.
  String localizedName(AppLocalizations loc) => switch ((id, name)) {
        ('acc_cash', 'Cash') => loc.accountNameCash,
        ('acc_card', 'Card') => loc.accountNameCard,
        _ => name,
      };

  Account copyWith({
    String? id,
    String? name,
    double? balance,
    String? iconCode,
    int? colorValue,
    bool? isSynced,
  }) {
    return Account(
      id: id ?? this.id,
      name: name ?? this.name,
      balance: balance ?? this.balance,
      iconCode: iconCode ?? this.iconCode,
      colorValue: colorValue ?? this.colorValue,
      isSynced: isSynced ?? this.isSynced,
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
        other.colorValue == colorValue &&
        other.isSynced == isSynced;
  }

  @override
  int get hashCode =>
      Object.hash(id, name, balance, iconCode, colorValue, isSynced);
}
