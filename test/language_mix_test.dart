import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:lumina/features/accounts/domain/entities/account.dart';
import 'package:lumina/features/categories/domain/entities/category_entity.dart';
import 'package:lumina/l10n/app_localizations.dart';

/// Names saved in one language must not stay on screen after switching.
void main() {
  final uk = lookupAppLocalizations(const Locale('uk'));
  final en = lookupAppLocalizations(const Locale('en'));

  Account account(String id, String name) => Account(
        id: id,
        name: name,
        balance: 0,
        iconCode: 'payments',
        colorValue: 0,
      );

  test('built-in accounts follow the language, renamed ones do not', () {
    for (final name in ['Cash', 'Готівка', 'Наличные']) {
      expect(account('acc_cash', name).localizedName(uk), 'Готівка');
      expect(account('acc_cash', name).localizedName(en), 'Cash');
    }
    expect(account('acc_card', 'Карта').localizedName(uk), 'Картка');
    expect(account('acc_card', 'ПриватБанк').localizedName(uk), 'ПриватБанк');
    expect(account('acc_123', 'Наличные').localizedName(uk), 'Наличные');
  });

  test('a record without a note follows the language, a note does not', () {
    String shown(String stored, String category) =>
        CategoryEntity.localizedNote(stored, category, uk);

    expect(shown('Еда и напитки', 'cat_food'), uk.catFood);
    expect(shown('Food & Drinks', 'cat_food'), uk.catFood);
    expect(shown('Перевод', CategoryEntity.transferId), uk.transfer);
    expect(shown('Кофе с собой', 'cat_food'), 'Кофе с собой');
    expect(shown('Транспорт', 'cat_food'), 'Транспорт');
    expect(shown('Кофе', 'cat_my-own'), 'Кофе');
  });

  test('search finds a built-in category by its name in any language', () {
    for (final query in ['їжа', 'Еда', 'drinks']) {
      expect(CategoryEntity.builtInNameContains('cat_food', query), isTrue);
    }
    expect(CategoryEntity.builtInNameContains('cat_food', 'транспорт'), false);
    expect(CategoryEntity.builtInNameContains('cat_my-own', 'їжа'), isFalse);
  });
}
