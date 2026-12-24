import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:lumina/core/database/hive_client.dart';
import 'package:lumina/features/bank_sync/data/monobank_store.dart';
import 'package:lumina/features/bank_sync/domain/mono_card_link.dart';
import 'package:lumina/features/categories/data/models/custom_category_model.dart';
import 'package:lumina/features/transactions/data/models/history_expense_model.dart';

/// One-time data fixes. Each runs once (flag in settings) and must be safe
/// to run on any data, including an empty store.
abstract final class DataMigrations {
  static Future<void> run() async {
    await _once('migration_goal_deposits_as_transfers_v1', _goalDeposits);
    await _once('migration_mono_cards_v1', _monoCards);
    await _once('migration_housing_color_v1', _housingColor);
  }

  static Future<void> _once(String key, Future<void> Function() fix) async {
    final settings = Hive.box<dynamic>(HiveClient.settingsBox);
    if (settings.get(key) == true) return;
    try {
      await fix();
      await settings.put(key, true);
    } catch (e, st) {
      // Not marked as done: it will retry on the next launch.
      debugPrint('Migration $key failed: $e\n$st');
    }
  }

  /// Only one Monobank card could be connected, stored under separate keys.
  static Future<void> _monoCards() async {
    final settings = Hive.box<dynamic>(HiveClient.settingsBox);
    final cardId = settings.get('mono_account_id');
    final accountId = settings.get('mono_lumina_account_id');
    if (cardId is String && accountId is String) {
      final lastSync = settings.get('mono_last_sync_ms');
      await settings.put(MonobankStore.cardsKey, [
        MonoCardLink(
          cardId: cardId,
          accountId: accountId,
          pan: settings.get('mono_pan') as String? ?? '',
          lastSync: lastSync is int
              ? DateTime.fromMillisecondsSinceEpoch(lastSync)
              : null,
        ).toMap(),
      ]);
    }
    await settings.deleteAll([
      'mono_account_id',
      'mono_lumina_account_id',
      'mono_pan',
      'mono_last_sync_ms',
    ]);
  }

  /// Housing and Shopping were both red and looked like one category in
  /// charts. A color the user picked is left alone.
  static Future<void> _housingColor() async {
    final box = Hive.box<CustomCategory>(HiveClient.categoriesBox);
    final housing = box.get('cat_housing');
    if (housing == null || housing.colorHex & 0xFFFFFF != 0xEF4444) return;
    await box.put(
      housing.id,
      CustomCategory.fromEntity(
        housing.toEntity().copyWith(colorHex: 0xFF06B6D4),
      ),
    );
  }

  /// Goal deposits used to be stored as expenses, inflating spending,
  /// limits and analytics. Saving is a transfer. Account balances are not
  /// affected: an expense and a target-less transfer both debit the source.
  static Future<void> _goalDeposits() async {
    final box = Hive.box<HistoryExpenseModel>(HiveClient.historyBox);
    final updates = <dynamic, HistoryExpenseModel>{};
    for (final key in box.keys) {
      final r = box.get(key);
      if (r == null) continue;
      if (r.categoryId == 'cat_goals' && r.type == TransactionType.expense) {
        updates[key] = r.copyWith(type: TransactionType.transfer);
      }
    }
    if (updates.isNotEmpty) await box.putAll(updates);
  }
}
