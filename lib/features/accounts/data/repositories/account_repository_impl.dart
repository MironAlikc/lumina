import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';
import 'package:lumina/core/database/hive_client.dart';
import 'package:lumina/features/accounts/data/models/account_model.dart';
import 'package:lumina/features/accounts/domain/entities/account.dart';
import 'package:lumina/features/accounts/domain/repositories/account_repository.dart';
import 'package:lumina/features/accounts/presentation/cubits/account_cubit.dart';
import 'package:lumina/features/transactions/data/models/history_expense_model.dart';

class AccountRepositoryImpl implements IAccountRepository {
  static const _defaultsCreatedKey = 'default_accounts_created';

  /// Prefix of accounts whose balance is owned by a bank sync.
  static const bankLinkedPrefix = 'acc_mono_';

  Box<AccountModel> get _accountsBox =>
      Hive.box<AccountModel>(HiveClient.accountsBox);

  Box<dynamic> get _settingsBox => Hive.box(HiveClient.settingsBox);

  static double _r2(double v) => (v * 100).round() / 100;

  List<Account> _currentEntities() =>
      _accountsBox.values.map((m) => m.toEntity()).toList();

  List<AccountModel> _defaultAccounts() => [
        AccountModel(
          id: 'acc_cash',
          name: 'Cash',
          balance: 0.0,
          iconCode: 'payments',
          colorValue: 0xFFD97706,
        ),
        AccountModel(
          id: 'acc_card',
          name: 'Card',
          balance: 0.0,
          iconCode: 'credit_card',
          colorValue: 0xFF0D9488,
        ),
      ];

  @override
  Future<List<Account>> loadAccounts() async {
    if (_accountsBox.isEmpty &&
        _settingsBox.get(_defaultsCreatedKey, defaultValue: false) != true) {
      await _accountsBox.putAll({
        for (final acc in _defaultAccounts()) acc.id: acc,
      });
      await _settingsBox.put(_defaultsCreatedKey, true);
    }
    return _currentEntities();
  }

  @override
  Future<List<Account>> addAccount(Account account) async {
    final model = AccountModel.fromEntity(account).copyWith(isSynced: false);
    await _accountsBox.put(model.id, model);
    return _currentEntities();
  }

  @override
  Future<List<Account>> updateAccount(Account account) async {
    final model = AccountModel.fromEntity(account).copyWith(isSynced: false);
    await _accountsBox.put(model.id, model);
    return _currentEntities();
  }

  @override
  Future<List<Account>> deleteAccount(String id) async {
    final historyBox = Hive.box<HistoryExpenseModel>(HiveClient.historyBox);
    final inUse = historyBox.values.any(
      (t) => t.accountId == id || t.targetAccountId == id,
    );
    if (inUse) throw AccountInUseException(id);

    await _accountsBox.delete(id);
    return _currentEntities();
  }

  Map<String, double> _deltas(HistoryExpenseModel t, {bool reverse = false}) {
    final k = reverse ? -1.0 : 1.0;
    final src = t.accountId;

    if (src == null) {
      // Money coming back into an account from outside the ledger
      // (e.g. savings returned when a goal is deleted).
      final dst = t.targetAccountId;
      if (t.type == TransactionType.transfer && dst != null) {
        return {dst: k * t.price};
      }
      return {};
    }

    return switch (t.type) {
      TransactionType.income => {src: k * t.price},
      TransactionType.expense => {src: -k * t.price},
      TransactionType.transfer => () {
          final dst = t.targetAccountId;
          // No target: money leaves the ledger without being spent
          // (e.g. moved into a savings goal).
          if (dst == null) return {src: -k * t.price};
          if (dst == src) {
            debugPrint('Warning: transfer to the same account ${t.id}');
            return {src: -k * t.price};
          }
          return {src: -k * t.price, dst: k * t.price};
        }(),
    };
  }

  Future<List<Account>> _apply(Map<String, double> deltas) async {
    if (deltas.isEmpty) return _currentEntities();
    final updates = <String, AccountModel>{};
    for (final e in deltas.entries) {
      // Bank-linked accounts (Monobank) take their balance from the bank on
      // every sync. Applying manual edits/deletes on top would make them
      // drift from the real balance until the next sync.
      if (e.key.startsWith(bankLinkedPrefix)) continue;
      final acc = _accountsBox.get(e.key);
      if (acc == null) throw StateError('Account ${e.key} not found');
      updates[e.key] = acc.copyWith(
        balance: _r2(acc.balance + e.value),
        isSynced: false,
      );
    }
    await _accountsBox.putAll(updates);
    return _currentEntities();
  }

  @override
  Future<List<Account>> processTransaction(HistoryExpenseModel t) =>
      _apply(_deltas(t));

  @override
  Future<List<Account>> rollbackTransaction(HistoryExpenseModel t) =>
      _apply(_deltas(t, reverse: true));

  @override
  Future<List<Account>> replaceTransaction(
    HistoryExpenseModel oldT,
    HistoryExpenseModel newT,
  ) {
    final merged = <String, double>{};
    for (final m in [_deltas(oldT, reverse: true), _deltas(newT)]) {
      m.forEach((k, v) => merged[k] = (merged[k] ?? 0) + v);
    }
    return _apply(merged);
  }
}
