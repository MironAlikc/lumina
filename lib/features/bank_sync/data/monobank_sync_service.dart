import 'package:flutter/foundation.dart';
import 'package:lumina/core/enums/app_currency.dart';
import 'package:lumina/features/accounts/data/repositories/account_repository_impl.dart';
import 'package:lumina/features/accounts/domain/entities/account.dart';
import 'package:lumina/features/accounts/presentation/cubits/account_cubit.dart';
import 'package:lumina/features/bank_sync/data/monobank_api.dart';
import 'package:lumina/features/bank_sync/data/monobank_store.dart';
import 'package:lumina/features/bank_sync/domain/bank_duplicate_matcher.dart';
import 'package:lumina/features/bank_sync/domain/mcc_category_mapper.dart';
import 'package:lumina/features/bank_sync/domain/mono_card_link.dart';
import 'package:lumina/features/bank_sync/domain/mono_models.dart';
import 'package:lumina/features/bank_sync/domain/mono_statement_mapper.dart';
import 'package:lumina/features/bank_sync/domain/own_transfer_matcher.dart';
import 'package:lumina/features/categories/domain/entities/category_entity.dart';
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

/// Keeps the connected Monobank cards up to date.
///
/// The bank allows one request per minute, so every [sync] refreshes one
/// card. Listeners are told when cards are waiting for their turn.
class MonobankSyncService with ChangeNotifier {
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
  DateTime? _dueSince;

  static int isoCode(AppCurrency c) => switch (c) {
        AppCurrency.uah => 980,
        AppCurrency.usd => 840,
        AppCurrency.eur => 978,
      };

  MonobankStore get store => _store;

  Future<bool> isConnected() async =>
      _store.cards.isNotEmpty && (await _store.readToken()) != null;

  /// Asks for fresh data of every card; [sync] then goes through them.
  void markAllDue() {
    _dueSince = _now();
    notifyListeners();
  }

  /// Cards are still waiting for a [sync].
  bool get hasPending => _store.cards.any(_isPending);

  bool _isPending(MonoCardLink card) {
    final last = card.lastSync;
    final due = _dueSince;
    return card.gap != null ||
        last == null ||
        (due != null && last.isBefore(due));
  }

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

  /// Connects the [selected] cards out of the [offered] ones and disconnects
  /// the rest. Each card gets a Lumina account with its real balance; the
  /// accounts and records of disconnected cards stay.
  Future<void> setCards({
    required String token,
    required List<MonoAccount> offered,
    required Set<String> selected,
    required AccountCubit accounts,
  }) async {
    final linked = {for (final c in _store.cards) c.cardId: c};
    for (final card in offered) {
      if (!selected.contains(card.id)) {
        linked.remove(card.id);
        continue;
      }
      final accountId = '${AccountRepositoryImpl.bankLinkedPrefix}${card.id}';
      await _saveAccount(accountId, card, accounts);
      linked[card.id] ??= MonoCardLink(
        cardId: card.id,
        accountId: accountId,
        pan: card.shortPan,
      );
    }
    await _store.writeToken(token);
    await _store.saveCards(linked.values.toList());
    notifyListeners();
  }

  Future<void> _saveAccount(
    String id,
    MonoAccount card,
    AccountCubit accounts,
  ) async {
    final balance = card.balance / 100;
    final existing =
        accounts.state.accounts.where((a) => a.id == id).firstOrNull;
    if (existing != null) {
      return accounts.updateAccount(existing.copyWith(balance: balance));
    }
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

  /// Imports new operations of the card that waited longest and returns how
  /// many were added.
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
    final cards = _store.cards;
    if (token == null || cards.isEmpty) {
      throw const MonobankNotConnectedException();
    }
    final pending = cards.where(_isPending);
    final card = (pending.isEmpty ? cards : pending).reduce(
      (a, b) => _requestedAt(b) < _requestedAt(a) ? b : a,
    );

    // Each run loads one window: first whatever is left of an earlier one,
    // otherwise everything since the last sync.
    final now = _now();
    final gap = card.gap;
    final last = card.lastSync;
    final to = gap?.to ?? now;
    final earliest = to.subtract(MonobankApi.maxStatementSpan);
    final wanted = gap?.from ?? last?.subtract(_overlap) ?? earliest;
    final from = wanted.isBefore(earliest) ? earliest : wanted;

    final items = await _call(() async {
      await _store.updateCard(card.requested(now));
      return _api.statement(token, accountId: card.cardId, from: from, to: to);
    });

    final (:added, :merged) = await _import(items, card.accountId);

    // The bank is the source of truth for the balance; the statement is
    // newest-first and each item carries the balance after it. Items of an
    // older window carry an outdated balance.
    if (gap == null && items.isNotEmpty) {
      final account = accounts.state.accounts
          .where((a) => a.id == card.accountId)
          .firstOrNull;
      if (account != null) {
        await accounts.updateAccount(
          account.copyWith(balance: items.first.balance / 100),
        );
      }
    }

    // A full page means older items of the window were cut off.
    var reached = from;
    if (items.length >= MonobankApi.pageSize) {
      final oldest =
          DateTime.fromMillisecondsSinceEpoch(items.last.time * 1000);
      if (oldest.isBefore(to)) reached = oldest;
    }
    await _store.updateCard(
      card.requested(now).synced(
            lastSync: gap == null ? now : last,
            gap: reached.isAfter(wanted) ? (from: wanted, to: reached) : null,
          ),
    );
    if (added + merged > 0) await history.loadRecords();
    notifyListeners();
    return added;
  }

  static int _requestedAt(MonoCardLink card) =>
      card.lastRequest?.millisecondsSinceEpoch ?? 0;

  /// `merged`: operations that completed a transfer between own cards.
  Future<({int added, int merged})> _import(
    List<MonoStatementItem> items,
    String luminaId,
  ) async {
    // From storage, not UI state: the source of truth for "already imported".
    final stored = _history.getAllExpenses();
    final handled = _history.getHandledImportIds();
    final records = _mapper(
      items: items,
      luminaAccountId: luminaId,
      existingIds: {for (final r in stored) r.id, ...handled},
      learnedCategories: MonoStatementMapper.learnCategories(stored),
    );
    final duplicates = BankDuplicateMatcher.match(
      bank: records,
      manual: stored.where(
        (r) => !MonoStatementMapper.isImported(r.id) && !handled.contains(r.id),
      ),
    );
    await _markHandled(duplicates);

    final linkedAccounts = {for (final c in _store.cards) c.accountId};
    final personToPerson = {
      for (final i in items)
        if (i.mcc == MccCategoryMapper.personToPerson)
          MonoStatementMapper.recordId(i),
    };
    final transfers = OwnTransferMatcher.match(
      incoming: records.where(
        (r) => personToPerson.contains(r.id) && !duplicates.containsKey(r.id),
      ),
      stored: stored.where(
        (r) =>
            MonoStatementMapper.isImported(r.id) &&
            linkedAccounts.contains(r.accountId),
      ),
    );
    await _history.markImportHandled(transfers.keys);

    var added = 0;
    for (final r in records) {
      if (duplicates.containsKey(r.id)) continue;
      final other = transfers[r.id];
      if (other != null) {
        final (from, to) = r.isExpense ? (r, other) : (other, r);
        await _history.saveExpense(
          other.copyWith(
            type: CategoryEntity.typeTransfer,
            category: CategoryEntity.transferId,
            accountId: from.accountId,
            targetAccountId: to.accountId,
          ),
        );
        continue;
      }
      await _history.saveExpense(r);
      added++;
    }
    return (added: added, merged: transfers.length);
  }

  /// Call after saving records by hand (a scanned receipt). If the bank
  /// already delivered that purchase, the detailed manual records replace it.
  /// The manual records are already saved, so a failure here only leaves a
  /// visible duplicate and must not fail the save.
  Future<void> replaceImported(
    Iterable<String> manualIds, {
    required HistoryCubit history,
  }) async {
    try {
      final ids = manualIds.toSet();
      final stored = _history.getAllExpenses();
      final duplicates = BankDuplicateMatcher.match(
        bank: stored.where((r) => MonoStatementMapper.isImported(r.id)),
        manual: stored.where((r) => ids.contains(r.id)),
      );
      await _markHandled(duplicates);
      for (final id in duplicates.keys) {
        await history.removeRecord(id);
      }
    } catch (e, st) {
      debugPrint('Replacing imported operations failed: $e\n$st');
    }
  }

  Future<void> _markHandled(Map<String, List<String>> duplicates) =>
      _history.markImportHandled([
        ...duplicates.keys,
        for (final ids in duplicates.values) ...ids,
      ]);

  Future<void> disconnect() async {
    await _store.clear();
    notifyListeners();
  }
}
