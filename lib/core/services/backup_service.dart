import 'dart:convert';
import 'dart:io';

import 'package:hive_flutter/hive_flutter.dart';
import 'package:lumina/core/database/hive_client.dart';
import 'package:lumina/features/accounts/data/models/account_model.dart';
import 'package:lumina/features/budgets/data/models/budget_model.dart';
import 'package:lumina/features/categories/data/models/custom_category_model.dart';
import 'package:lumina/features/goals/data/models/goal_expense_model.dart';
import 'package:lumina/features/recurring/data/models/recurring_expense_model.dart';
import 'package:lumina/features/transactions/data/models/history_expense_model.dart';
import 'package:path_provider/path_provider.dart';

/// The file is not a Lumina backup, is damaged, or comes from a newer app.
class BackupFormatException implements Exception {
  const BackupFormatException(this.reason);
  final String reason;

  @override
  String toString() => 'BackupFormatException: $reason';
}

/// A fully parsed and validated backup. Nothing is written to the database
/// until a [BackupSnapshot] has been built, so a broken file can never leave
/// the app half-restored.
class BackupSnapshot {
  const BackupSnapshot({
    required this.createdAt,
    required this.transactions,
    required this.accounts,
    required this.categories,
    required this.goals,
    required this.budgets,
    required this.recurring,
    required this.settings,
  });

  final DateTime createdAt;
  final List<HistoryExpenseModel> transactions;
  final List<AccountModel> accounts;
  final List<CustomCategory> categories;
  final List<GoalExpenseModel> goals;
  final List<BudgetModel> budgets;
  final List<RecurringExpenseModel> recurring;
  final Map<String, Object?> settings;
}

/// Full local backup to / restore from a versioned JSON file.
///
/// Models are mapped field by field (not via Hive's binary format) so a
/// backup stays readable and restorable across app and Hive versions.
class BackupService {
  const BackupService();

  static const formatVersion = 1;
  static const _appId = 'lumina';
  static const _safetyFileName = 'lumina_before_restore.json';

  /// Device-specific settings that must not travel between devices.
  static const _excludedSettings = {
    'is_biometric_enabled',
    // Bank link: the token lives in the device keychain and is not backed
    // up, so the link must not travel without it.
    'mono_account_id',
    'mono_lumina_account_id',
    'mono_pan',
    'mono_last_sync_ms',
    'mono_last_call_ms',
  };

  // ── Create ──────────────────────────────────────────────────────────────

  String encodeCurrent({DateTime? now}) {
    final createdAt = now ?? DateTime.now();
    final settingsBox = Hive.box<dynamic>(HiveClient.settingsBox);
    final settings = <String, Object?>{};
    for (final key in settingsBox.keys) {
      if (key is! String || _excludedSettings.contains(key)) continue;
      final value = settingsBox.get(key);
      if (value == null || value is String || value is num || value is bool) {
        settings[key] = value;
      }
    }

    final payload = {
      'app': _appId,
      'format': formatVersion,
      'createdAt': createdAt.toIso8601String(),
      'data': {
        'transactions': [
          for (final m
              in Hive.box<HistoryExpenseModel>(HiveClient.historyBox).values)
            transactionToJson(m),
        ],
        'accounts': [
          for (final m in Hive.box<AccountModel>(HiveClient.accountsBox).values)
            accountToJson(m),
        ],
        'categories': [
          for (final m
              in Hive.box<CustomCategory>(HiveClient.categoriesBox).values)
            categoryToJson(m),
        ],
        'goals': [
          for (final m
              in Hive.box<GoalExpenseModel>(HiveClient.goalsBox).values)
            goalToJson(m),
        ],
        'budgets': [
          for (final m in Hive.box<BudgetModel>(HiveClient.budgetsBox).values)
            budgetToJson(m),
        ],
        'recurring': [
          for (final m
              in Hive.box<RecurringExpenseModel>(HiveClient.recurringBox)
                  .values)
            recurringToJson(m),
        ],
        'settings': settings,
      },
    };
    return const JsonEncoder.withIndent('  ').convert(payload);
  }

  /// Writes a backup to a temp file ready to be shared / saved by the user.
  Future<File> writeBackupFile({DateTime? now}) async {
    final createdAt = now ?? DateTime.now();
    final dir = await getTemporaryDirectory();
    String two(int v) => v.toString().padLeft(2, '0');
    final name = 'lumina-backup-${createdAt.year}-${two(createdAt.month)}-'
        '${two(createdAt.day)}.json';
    final file = File('${dir.path}/$name');
    return file.writeAsString(encodeCurrent(now: createdAt), flush: true);
  }

  // ── Parse & validate ────────────────────────────────────────────────────

  BackupSnapshot parse(String raw) {
    final Object? decoded;
    try {
      decoded = jsonDecode(raw);
    } on FormatException {
      throw const BackupFormatException('not json');
    }
    if (decoded is! Map<String, dynamic> || decoded['app'] != _appId) {
      throw const BackupFormatException('not a lumina backup');
    }
    final format = decoded['format'];
    if (format is! int || format < 1) {
      throw const BackupFormatException('bad format');
    }
    if (format > formatVersion) {
      throw const BackupFormatException('newer app version');
    }
    final data = decoded['data'];
    if (data is! Map<String, dynamic>) {
      throw const BackupFormatException('no data');
    }

    List<T> list<T>(String key, T Function(Map<String, dynamic>) read) {
      final items = data[key] ?? const [];
      if (items is! List) throw BackupFormatException('$key is not a list');
      try {
        return [for (final e in items) read(e as Map<String, dynamic>)];
      } on BackupFormatException {
        rethrow;
      } catch (e) {
        throw BackupFormatException('$key: $e');
      }
    }

    final rawSettings = data['settings'] ?? const <String, dynamic>{};
    if (rawSettings is! Map<String, dynamic>) {
      throw const BackupFormatException('settings is not a map');
    }

    return BackupSnapshot(
      createdAt: DateTime.tryParse('${decoded['createdAt']}') ?? DateTime(0),
      transactions: list('transactions', transactionFromJson),
      accounts: list('accounts', accountFromJson),
      categories: list('categories', categoryFromJson),
      goals: list('goals', goalFromJson),
      budgets: list('budgets', budgetFromJson),
      recurring: list('recurring', recurringFromJson),
      settings: {
        for (final e in rawSettings.entries)
          if (!_excludedSettings.contains(e.key) &&
              (e.value == null ||
                  e.value is String ||
                  e.value is num ||
                  e.value is bool))
            e.key: e.value,
      },
    );
  }

  // ── Restore ─────────────────────────────────────────────────────────────

  /// Replaces all local data with [snapshot]. The current data is saved
  /// first, so [undoLastRestore] can bring it back.
  Future<void> restore(BackupSnapshot snapshot) async {
    final safety = await _safetyFile();
    await safety.writeAsString(encodeCurrent(), flush: true);
    await _write(snapshot);
  }

  Future<bool> hasUndo() async => (await _safetyFile()).exists();

  /// Puts back the data that was there before the last [restore].
  Future<void> undoLastRestore() async {
    final safety = await _safetyFile();
    if (!await safety.exists()) return;
    final snapshot = parse(await safety.readAsString());
    await _write(snapshot);
    await safety.delete();
  }

  Future<File> _safetyFile() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/$_safetyFileName');
  }

  Future<void> _write(BackupSnapshot s) async {
    Future<void> replace<T>(String box, Map<String, T> entries) async {
      final b = Hive.box<T>(box);
      await b.clear();
      if (entries.isNotEmpty) await b.putAll(entries);
    }

    await replace<HistoryExpenseModel>(
      HiveClient.historyBox,
      {for (final m in s.transactions) m.id: m},
    );
    await replace<AccountModel>(
      HiveClient.accountsBox,
      {for (final m in s.accounts) m.id: m},
    );
    await replace<CustomCategory>(
      HiveClient.categoriesBox,
      {for (final m in s.categories) m.id: m},
    );
    await replace<GoalExpenseModel>(
      HiveClient.goalsBox,
      {for (final m in s.goals) m.id: m},
    );
    await replace<BudgetModel>(
      HiveClient.budgetsBox,
      {for (final m in s.budgets) m.id: m},
    );
    await replace<RecurringExpenseModel>(
      HiveClient.recurringBox,
      {for (final m in s.recurring) m.id: m},
    );

    // Settings are merged, not cleared: device-only keys stay untouched.
    final settings = Hive.box<dynamic>(HiveClient.settingsBox);
    await settings.putAll(s.settings);
  }

  // ── Model mapping ───────────────────────────────────────────────────────

  static Map<String, Object?> transactionToJson(HistoryExpenseModel m) => {
        'id': m.id,
        'date': m.date.toIso8601String(),
        'productName': m.productName,
        'price': m.price,
        'isSynced': m.isSynced,
        'categoryId': m.categoryId,
        'type': m.type.name,
        'categoryName': m.categoryName,
        'accountId': m.accountId,
        'targetAccountId': m.targetAccountId,
      };

  static HistoryExpenseModel transactionFromJson(Map<String, dynamic> j) =>
      HistoryExpenseModel(
        id: _str(j, 'id'),
        date: _date(j, 'date'),
        productName: _str(j, 'productName'),
        price: _num(j, 'price'),
        isSynced: j['isSynced'] == true,
        categoryId: _str(j, 'categoryId'),
        type: TransactionType.values.firstWhere(
          (t) => t.name == j['type'],
          orElse: () => throw BackupFormatException('bad type ${j['type']}'),
        ),
        categoryName: j['categoryName'] as String?,
        accountId: j['accountId'] as String?,
        targetAccountId: j['targetAccountId'] as String?,
      );

  static Map<String, Object?> accountToJson(AccountModel m) => {
        'id': m.id,
        'name': m.name,
        'balance': m.balance,
        'iconCode': m.iconCode,
        'colorValue': m.colorValue,
        'isSynced': m.isSynced,
      };

  static AccountModel accountFromJson(Map<String, dynamic> j) => AccountModel(
        id: _str(j, 'id'),
        name: _str(j, 'name'),
        balance: _num(j, 'balance'),
        iconCode: _str(j, 'iconCode'),
        colorValue: _int(j, 'colorValue'),
        isSynced: j['isSynced'] == true,
      );

  static Map<String, Object?> categoryToJson(CustomCategory m) => {
        'id': m.id,
        'name': m.name,
        'iconKey': m.iconKey,
        'colorHex': m.colorHex,
        'type': m.type,
      };

  static CustomCategory categoryFromJson(Map<String, dynamic> j) =>
      CustomCategory(
        id: _str(j, 'id'),
        name: _str(j, 'name'),
        iconKey: _str(j, 'iconKey'),
        colorHex: _int(j, 'colorHex'),
        type: _str(j, 'type'),
      );

  static Map<String, Object?> goalToJson(GoalExpenseModel m) => {
        'id': m.id,
        'title': m.title,
        'targetAmount': m.targetAmount,
        'currentAmount': m.currentAmount,
        'icon': m.icon,
        'colorValue': m.colorValue,
      };

  static GoalExpenseModel goalFromJson(Map<String, dynamic> j) =>
      GoalExpenseModel(
        id: _str(j, 'id'),
        title: _str(j, 'title'),
        targetAmount: _num(j, 'targetAmount'),
        currentAmount: _num(j, 'currentAmount'),
        icon: _str(j, 'icon'),
        colorValue: _int(j, 'colorValue'),
      );

  static Map<String, Object?> budgetToJson(BudgetModel m) => {
        'id': m.id,
        'categoryId': m.categoryId,
        'limitAmount': m.limitAmount,
        'month': m.month,
        'year': m.year,
      };

  static BudgetModel budgetFromJson(Map<String, dynamic> j) => BudgetModel(
        id: _str(j, 'id'),
        categoryId: _str(j, 'categoryId'),
        limitAmount: _num(j, 'limitAmount'),
        month: _int(j, 'month'),
        year: _int(j, 'year'),
      );

  static Map<String, Object?> recurringToJson(RecurringExpenseModel m) => {
        'id': m.id,
        'productName': m.productName,
        'price': m.price,
        'categoryId': m.categoryId,
        'isIncome': m.isIncome,
        'dayOfMonth': m.dayOfMonth,
        'typeName': m.typeName,
        'lastProcessedMonth': m.lastProcessedMonth,
        'lastProcessedYear': m.lastProcessedYear,
        'accountId': m.accountId,
      };

  static RecurringExpenseModel recurringFromJson(Map<String, dynamic> j) =>
      RecurringExpenseModel(
        id: _str(j, 'id'),
        productName: _str(j, 'productName'),
        price: _num(j, 'price'),
        categoryId: _str(j, 'categoryId'),
        isIncome: j['isIncome'] == true,
        dayOfMonth: _int(j, 'dayOfMonth'),
        typeName: _str(j, 'typeName'),
        lastProcessedMonth: _int(j, 'lastProcessedMonth'),
        lastProcessedYear: _int(j, 'lastProcessedYear'),
        accountId: j['accountId'] as String?,
      );

  // Strict readers: a missing or mistyped required field rejects the file.
  static String _str(Map<String, dynamic> j, String k) {
    final v = j[k];
    if (v is String) return v;
    throw BackupFormatException('$k missing');
  }

  static double _num(Map<String, dynamic> j, String k) {
    final v = j[k];
    if (v is num && v.isFinite) return v.toDouble();
    throw BackupFormatException('$k is not a number');
  }

  static int _int(Map<String, dynamic> j, String k) {
    final v = j[k];
    if (v is int) return v;
    throw BackupFormatException('$k is not an integer');
  }

  static DateTime _date(Map<String, dynamic> j, String k) {
    final v = DateTime.tryParse('${j[k]}');
    if (v != null) return v;
    throw BackupFormatException('$k is not a date');
  }
}
