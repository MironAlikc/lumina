import 'package:flutter/foundation.dart';
import 'package:lumina/core/enums/app_currency.dart';
import 'package:lumina/features/accounts/domain/entities/account.dart';
import 'package:lumina/features/accounts/presentation/cubits/account_cubit.dart';
import 'package:lumina/features/bank_sync/data/monobank_api.dart';
import 'package:lumina/features/bank_sync/data/monobank_store.dart';
import 'package:lumina/features/bank_sync/domain/mono_models.dart';
import 'package:lumina/features/bank_sync/domain/mono_statement_mapper.dart';
import 'package:lumina/features/transactions/domain/repositories/history_repository.dart';
import 'package:lumina/features/transactions/presentation/cubits/history_cubit.dart';

/// The API allows one request per minute; [wait] is how long is left.
class MonobankCooldownException extends MonobankException {
  const MonobankCooldownException(this.wait);
  final Duration wait;
}

/// Not connected (no token or no linked card).
class MonobankNotConnectedException extends MonobankException {
  const MonobankNotConnectedException();
}

class MonobankSyncService {
  MonobankSyncService({
    required IHistoryRepository historyRepository,
    MonobankApi? api,
    MonobankStore? store,
    DateTime Function()? clock,
  })  : _history = historyRepository,
        _api = api ?? MonobankApi(),
        _store = store ?? MonobankStore(),
        _now = clock ?? DateTime.now;

  final IHistoryRepository _history;
  final MonobankApi _api;
  final MonobankStore _store;
  final DateTime Function() _now;
  static const _mapper = MonoStatementMapper();

  /// Re-read a little before the last sync: late-posted operations
  /// (holds settling, delayed merchants) are picked up, duplicates are not.
  static const _overlap = Duration(hours: 6);

  Future<void>? _running;

  static int isoCode(AppCurrency c) => switch (c) {
        AppCurrency.uah => 980,
        AppCurrency.usd => 840,
        AppCurrency.eur => 978,
      };

  MonobankStore get store => _store;

  Future<bool> isConnected() async =>
      _store.luminaAccountId != null && (await _store.readToken()) != null;

  Duration cooldownLeft() {
    final last = _store.lastCall;
    if (last == null) return Duration.zero;
    final left = MonobankApi.minInterval - _now().difference(last);
    return left.isNegative ? Duration.zero : left;
  }

  Future<T> _call<T>(Future<T> Function() request) async {
    final left = cooldownLeft();
    if (left > Duration.zero) throw MonobankCooldownException(left);
    // Count the attempt even if it fails: the bank counts it too.
    await _store.setLastCall(_now());
    return request();
  }

  /// Validates the token and lists cards in the app currency.
  Future<List<MonoAccount>> fetchAccounts(
    String token,
    AppCurrency currency,
  ) async {
    final all = await _call(() => _api.clientInfo(token));
    final code = isoCode(currency);
    return [
      for (final a in all)
        if (a.currencyCode == code) a,
    ];
  }

  /// Saves the token and links [card] to a Lumina account that starts with
  /// the card's real balance.
  Future<void> link({
    required String token,
    required MonoAccount card,
    required AccountCubit accounts,
  }) async {
    final id = 'acc_mono_${card.id}';
    final balance = card.balance / 100;
    final existing = accounts.state.accounts.where((a) => a.id == id);
    if (existing.isNotEmpty) {
      await accounts.updateAccount(existing.first.copyWith(balance: balance));
    } else {
      await accounts.addAccount(
        Account(
          id: id,
          name: 'Monobank ${card.shortPan}',
          balance: balance,
          iconCode: 'credit_card',
          colorValue: 0xFF1C1C1E,
        ),
      );
    }
    await _store.writeToken(token);
    await _store.saveLink(
      monoAccountId: card.id,
      luminaAccountId: id,
      pan: card.shortPan,
    );
  }

  /// Imports new operations and returns how many were added.
  /// Concurrent calls share one run.
  Future<int> sync({
    required AccountCubit accounts,
    required HistoryCubit history,
  }) {
    final running = _running;
    if (running != null) return running.then((_) => 0);
    final future = _sync(accounts, history);
    // The caller handles errors of [future]; the shared handle must not
    // surface them a second time as an unhandled async error.
    final shared = future.then<void>((_) {}, onError: (Object _) {});
    _running = shared;
    shared.whenComplete(() => _running = null);
    return future;
  }

  Future<int> _sync(AccountCubit accounts, HistoryCubit history) async {
    final token = await _store.readToken();
    final monoId = _store.monoAccountId;
    final luminaId = _store.luminaAccountId;
    if (token == null || monoId == null || luminaId == null) {
      throw const MonobankNotConnectedException();
    }

    final now = _now();
    final oldest = now.subtract(MonobankApi.maxStatementSpan);
    final last = _store.lastSync;
    var from = last == null ? oldest : last.subtract(_overlap);
    if (from.isBefore(oldest)) from = oldest;

    final items = await _call(
      () => _api.statement(token, accountId: monoId, from: from, to: now),
    );

    // From storage, not UI state: the source of truth for "already imported".
    final stored = _history.getAllExpenses();
    final existingIds = {for (final r in stored) r.id};
    final records = _mapper(
      items: items,
      luminaAccountId: luminaId,
      existingIds: existingIds,
      learnedCategories: MonoStatementMapper.learnCategories(stored),
    );
    for (final r in records) {
      await _history.saveExpense(r);
    }

    // The bank is the source of truth for the balance; the statement is
    // newest-first and each item carries the balance after it.
    if (items.isNotEmpty) {
      final account =
          accounts.state.accounts.where((a) => a.id == luminaId).firstOrNull;
      if (account != null) {
        await accounts.updateAccount(
          account.copyWith(balance: items.first.balance / 100),
        );
      }
    }

    await _store.setLastSync(now);
    if (records.isNotEmpty) await history.loadRecords();
    if (items.length >= MonobankApi.pageSize) {
      debugPrint('Monobank: page full, older items of the window skipped');
    }
    return records.length;
  }

  Future<void> disconnect() => _store.clear();
}
