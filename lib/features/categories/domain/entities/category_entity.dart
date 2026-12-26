import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:lumina/l10n/app_localizations.dart';

class CategoryEntity extends Equatable {
  const CategoryEntity({
    required this.id,
    required this.name,
    required this.iconKey,
    required this.colorHex,
    required this.type,
  });

  final String id;
  final String name;
  final String iconKey;
  final int colorHex;
  final String type;

  static const typeExpense = 'expense';
  static const typeIncome = 'income';
  static const typeTransfer = 'transfer';
  static const transferId = 'cat_transfer';

  static const defaultIds = {
    'cat_food',
    'cat_transport',
    'cat_shopping',
    'cat_entertainment',
    'cat_housing',
    'cat_salary',
    'cat_income',
    transferId,
  };

  static const icons = <String, IconData>{
    'food': Icons.fastfood_rounded,
    'transport': Icons.directions_car_rounded,
    'shopping': Icons.local_mall_rounded,
    'entertainment': Icons.confirmation_number_rounded,
    'health': Icons.medical_services_rounded,
    'education': Icons.school_rounded,
    'home': Icons.home_rounded,
    'housing': Icons.home_rounded,
    'wallet': Icons.account_balance_wallet_rounded,
    'salary': Icons.account_balance_wallet_rounded,
    'transfer': Icons.swap_horiz_rounded,
    'category': Icons.category_rounded,
  };

  bool get isIncome => type == typeIncome;
  bool get isTransfer => type == typeTransfer;
  bool get isDefault => defaultIds.contains(id);

  Color get color => Color(0xFF000000 | (colorHex & 0xFFFFFF));

  IconData get icon => icons[iconKey] ?? Icons.category_rounded;

  String localizedName(AppLocalizations loc) => builtInName(id, loc) ?? name;

  /// Name of a built-in category, or null for the user's own ones.
  static String? builtInName(String id, AppLocalizations loc) {
    return switch (id) {
      'cat_food' => loc.catFood,
      'cat_transport' => loc.catTransport,
      'cat_shopping' => loc.catShopping,
      'cat_entertainment' => loc.catEntertainment,
      'cat_housing' => loc.catHousing,
      'cat_salary' || 'cat_income' => loc.catSalary,
      transferId => loc.transfer,
      _ => null,
    };
  }

  /// Whether a built-in category is called [query] in any app language, so
  /// search finds a record by the name on screen and by the stored one.
  static bool builtInNameContains(String id, String query) {
    final needle = query.trim().toLowerCase();
    return AppLocalizations.supportedLocales.any(
      (l) =>
          builtInName(id, lookupAppLocalizations(l))
              ?.toLowerCase()
              .contains(needle) ??
          false,
    );
  }

  /// A record without a note is stored under the name of its category, in the
  /// language of that moment. Shows such names in the current language and
  /// leaves the user's own notes alone.
  static String localizedNote(
    String stored,
    String categoryId,
    AppLocalizations loc,
  ) {
    final note = stored.trim();
    final builtIn = builtInName(categoryId, loc);
    if (builtIn == null) return note;
    final needle = note.toLowerCase();
    final isCategoryName = AppLocalizations.supportedLocales.any(
      (l) =>
          builtInName(categoryId, lookupAppLocalizations(l))!.toLowerCase() ==
          needle,
    );
    return isCategoryName ? builtIn : note;
  }

  CategoryEntity copyWith({
    String? id,
    String? name,
    String? iconKey,
    int? colorHex,
    String? type,
  }) {
    return CategoryEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      iconKey: iconKey ?? this.iconKey,
      colorHex: colorHex ?? this.colorHex,
      type: type ?? this.type,
    );
  }

  static List<CategoryEntity> defaults() => const [
        CategoryEntity(
          id: 'cat_food',
          name: 'Food',
          iconKey: 'food',
          colorHex: 0xFFFF9F43,
          type: typeExpense,
        ),
        CategoryEntity(
          id: 'cat_transport',
          name: 'Transport',
          iconKey: 'transport',
          colorHex: 0xFF3B82F6,
          type: typeExpense,
        ),
        CategoryEntity(
          id: 'cat_shopping',
          name: 'Shopping',
          iconKey: 'shopping',
          colorHex: 0xFFFF4757,
          type: typeExpense,
        ),
        CategoryEntity(
          id: 'cat_entertainment',
          name: 'Entertainment',
          iconKey: 'entertainment',
          colorHex: 0xFF8B5CF6,
          type: typeExpense,
        ),
        CategoryEntity(
          id: 'cat_housing',
          name: 'Housing',
          iconKey: 'home',
          // Not red: that is Shopping, next to it in charts.
          colorHex: 0xFF06B6D4,
          type: typeExpense,
        ),
        CategoryEntity(
          id: 'cat_salary',
          name: 'Salary',
          iconKey: 'wallet',
          colorHex: 0xFF2ECC71,
          type: typeIncome,
        ),
        CategoryEntity(
          id: transferId,
          name: 'Transfer',
          iconKey: 'transfer',
          colorHex: 0xFF0D9488,
          type: typeTransfer,
        ),
      ];

  @override
  List<Object?> get props => [id, name, iconKey, colorHex, type];
}
