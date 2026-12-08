import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:lumina/core/database/hive_client.dart';
import 'package:lumina/features/transactions/data/models/history_expense_model.dart';

/// One-time data fixes. Each runs once (flag in settings) and must be safe
/// to run on any data, including an empty store.
abstract final class DataMigrations {
  static Future<void> run() async {
    await _once('migration_goal_deposits_as_transfers_v1', _goalDeposits);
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
        updates[key] =
            r.copyWith(type: TransactionType.transfer, isSynced: false);
      }
    }
    if (updates.isNotEmpty) await box.putAll(updates);
  }
}
