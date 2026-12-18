import 'package:hive_flutter/hive_flutter.dart';
import 'package:lumina/core/database/hive_client.dart';
import 'package:lumina/features/accounts/data/models/account_model.dart';
import 'package:lumina/features/transactions/data/models/history_expense_model.dart';

/// Whether the first-run onboarding has been completed.
abstract final class OnboardingStore {
  static const _key = 'onboarding_completed';

  static Box<dynamic> get _settings =>
      Hive.box<dynamic>(HiveClient.settingsBox);

  /// Synchronous so the router can use it in `redirect`.
  static bool get isCompleted => _settings.get(_key) == true;

  static Future<void> markCompleted() => _settings.put(_key, true);

  /// Call once at startup, after Hive is open. People who already use the
  /// app (records exist or a balance was set) never see the onboarding.
  static Future<void> skipForExistingUsers() async {
    if (isCompleted) return;
    final hasRecords =
        Hive.box<HistoryExpenseModel>(HiveClient.historyBox).isNotEmpty;
    final hasBalance = Hive.box<AccountModel>(HiveClient.accountsBox)
        .values
        .any((a) => a.balance != 0);
    if (hasRecords || hasBalance) await markCompleted();
  }
}
