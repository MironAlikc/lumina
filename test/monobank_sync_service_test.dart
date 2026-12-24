import 'dart:convert';
import 'dart:io';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lumina/core/database/data_migrations.dart';
import 'package:lumina/core/database/hive_client.dart';
import 'package:lumina/features/accounts/data/repositories/account_repository_impl.dart';
import 'package:lumina/features/accounts/domain/entities/account.dart';
import 'package:lumina/features/accounts/presentation/cubits/account_cubit.dart';
import 'package:lumina/features/bank_sync/data/monobank_api.dart';
import 'package:lumina/features/bank_sync/data/monobank_store.dart';
import 'package:lumina/features/bank_sync/data/monobank_sync_service.dart';
import 'package:lumina/features/bank_sync/domain/mono_card_link.dart';
import 'package:lumina/features/bank_sync/domain/mono_models.dart';
import 'package:lumina/features/transactions/data/repositories/history_repository_impl.dart';
import 'package:lumina/features/transactions/domain/entities/history_expense.dart';
import 'package:lumina/features/transactions/presentation/cubits/history_cubit.dart';

const _accountId = 'acc_mono_card';

/// Answers like the bank: newest first, at most 500 items per request.
class _FakeBank {
  final operations = <({String id, DateTime time, int amount})>[];

  /// Operations that belong to another card than 'card', by operation id.
  final otherCards = <String, String>{};
  final personToPerson = <String>{};
  int balance = 100000;
  int requests = 0;

  http.Client get client => MockClient((request) async {
        requests++;
        final [..., card, from, to] = request.url.pathSegments;
        final items = [
          for (final o in operations)
            if ((otherCards[o.id] ?? 'card') == card &&
                _seconds(o.time) >= int.parse(from) &&
                _seconds(o.time) <= int.parse(to))
              {
                'id': o.id,
                'time': _seconds(o.time),
                'description': 'Shop',
                'mcc': personToPerson.contains(o.id) ? 4829 : 5411,
                'amount': o.amount,
                'balance': balance - requests,
              },
        ]..sort((a, b) => (b['time']! as int).compareTo(a['time']! as int));
        return http.Response(jsonEncode(items.take(500).toList()), 200);
      });

  static int _seconds(DateTime t) => t.millisecondsSinceEpoch ~/ 1000;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory dir;
  late _FakeBank bank;
  late DateTime now;
  late HistoryRepositoryImpl repository;
  late AccountCubit accounts;
  late HistoryCubit history;
  late MonobankStore store;
  late MonobankSyncService service;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('lumina_sync_test');
    Hive.init(dir.path);
    await HiveClient().init();
    FlutterSecureStorage.setMockInitialValues({'monobank_token': 'test'});

    bank = _FakeBank();
    now = DateTime(2026, 12, 20, 15);
    repository = HistoryRepositoryImpl();
    accounts = AccountCubit(AccountRepositoryImpl());
    await accounts.addAccount(
      const Account(
        id: _accountId,
        name: 'Monobank',
        balance: 0,
        iconCode: 'credit_card',
        colorValue: 0,
      ),
    );
    history = HistoryCubit(repository, accountCubit: accounts);
    store = MonobankStore();
    await store.saveCards([
      const MonoCardLink(cardId: 'card', accountId: _accountId, pan: ''),
    ]);
    service = MonobankSyncService(
      historyRepository: repository,
      api: MonobankApi(client: bank.client),
      store: store,
      clock: () => now,
    );
  });

  tearDown(() async {
    await history.close();
    await accounts.close();
    await Hive.close();
    await dir.delete(recursive: true);
  });

  Future<int> sync() {
    now = now.add(const Duration(minutes: 2));
    return service.sync(accounts: accounts, history: history);
  }

  double balance() =>
      accounts.state.accounts.firstWhere((a) => a.id == _accountId).balance;

  HistoryExpense receiptLine(String id, double price) => HistoryExpense(
        id: id,
        date: DateTime(2026, 12, 20, 14, 5),
        productName: id,
        price: price,
        category: 'cat_food',
        type: 'expense',
        accountId: _accountId,
      );

  test('operations beyond one full page are loaded by the next syncs',
      () async {
    for (var i = 0; i < 1100; i++) {
      bank.operations.add(
        (id: '$i', time: now.subtract(Duration(minutes: 10 * i)), amount: -100),
      );
    }

    await sync();
    expect(service.hasPending, isTrue);
    final fresh = balance();
    await sync();
    await sync();

    expect(service.hasPending, isFalse);
    expect(repository.getAllExpenses(), hasLength(1100));
    expect(balance(), fresh, reason: 'old pages carry an outdated balance');
  });

  test('a break longer than one statement window loses nothing', () async {
    await sync();
    bank.operations
        .add((id: 'x', time: now.add(const Duration(days: 3)), amount: -500));
    now = now.add(const Duration(days: 80));

    var runs = 0;
    do {
      await sync();
      runs++;
    } while (service.hasPending && runs < 10);

    expect(runs, 3);
    expect(repository.getById('mono_x')?.price, 5);
  });

  test('a deleted operation does not come back', () async {
    bank.operations.add(
      (id: 'a', time: now.subtract(const Duration(hours: 1)), amount: -5000),
    );
    expect(await sync(), 1);
    await history.removeRecord('mono_a');
    expect(await sync(), 0);
    expect(repository.getAllExpenses(), isEmpty);
  });

  test('receipt scanned before the bank delivers the payment', () async {
    await history.addRecord(receiptLine('bread', 32.5));
    await history.addRecord(receiptLine('milk', 45.9));
    bank.operations
        .add((id: 'a', time: DateTime(2026, 12, 20, 14, 4), amount: -7840));

    expect(await sync(), 0);

    // The receipt is used up: an equal purchase later is a new one.
    bank.operations
        .add((id: 'b', time: DateTime(2026, 12, 20, 15, 3), amount: -7840));
    expect(await sync(), 1);
    expect(repository.getAllExpenses(), hasLength(3));
  });

  test('receipt scanned after the bank delivered the payment', () async {
    bank.operations
        .add((id: 'a', time: DateTime(2026, 12, 20, 14, 4), amount: -7840));
    expect(await sync(), 1);

    await history.addRecord(receiptLine('bread', 32.5));
    await history.addRecord(receiptLine('milk', 45.9));
    await service.replaceImported(['bread', 'milk'], history: history);

    expect(await sync(), 0);
    expect(
      repository.getAllExpenses().map((r) => r.id),
      unorderedEquals(['bread', 'milk']),
    );
  });

  group('several cards', () {
    MonoAccount card(String id) => MonoAccount(
          id: id,
          balance: 5000,
          currencyCode: 980,
          maskedPan: const ['537541******1234'],
          type: 'black',
        );

    Future<void> choose(Set<String> selected) => service.setCards(
          token: 'test',
          offered: [card('card'), card('white')],
          selected: selected,
          accounts: accounts,
        );

    test('take turns, one request each', () async {
      await choose({'card', 'white'});
      bank.otherCards['w'] = 'white';
      bank.operations.addAll([
        (id: 'a', time: now, amount: -100),
        (id: 'w', time: now, amount: -200),
      ]);

      await sync();
      expect(service.hasPending, isTrue);
      await sync();
      expect(service.hasPending, isFalse);
      expect(bank.requests, 2);
      expect(repository.getById('mono_a')?.accountId, _accountId);
      expect(repository.getById('mono_w')?.accountId, 'acc_mono_white');

      now = now.add(const Duration(minutes: 5));
      service.markAllDue();
      expect(service.hasPending, isTrue);
    });

    test('choosing again keeps progress and drops unselected cards', () async {
      await sync();
      final synced = store.cards.single.lastSync;
      await choose({'card', 'white'});
      expect(store.cards.first.lastSync, synced);
      await choose({'white'});
      expect(store.cards.single.cardId, 'white');
      expect(accounts.state.accounts.map((a) => a.id), contains(_accountId));
    });

    for (final (name, card, white) in [
      ('from the first card', -30000, 30000),
      ('to the first card', 30000, -30000),
    ]) {
      test('own transfer $name is neither spending nor income', () async {
        await choose({'card', 'white'});
        bank.otherCards['w'] = 'white';
        bank.personToPerson.addAll(['a', 'w']);
        bank.operations.addAll([
          (id: 'a', time: now, amount: card),
          (id: 'w', time: now.add(const Duration(seconds: 3)), amount: white),
        ]);
        await sync();
        await sync();

        final record = repository.getAllExpenses().single;
        expect(record.isTransfer, isTrue);
        expect(record.price, 300);
        expect(
          (record.accountId, record.targetAccountId),
          card < 0
              ? (_accountId, 'acc_mono_white')
              : ('acc_mono_white', _accountId),
        );

        // The overlap re-reads both sides; nothing may be added again.
        service.markAllDue();
        await sync();
        await sync();
        expect(repository.getAllExpenses(), hasLength(1));
      });
    }
  });

  test('the single card of older versions stays connected', () async {
    final settings = Hive.box<dynamic>(HiveClient.settingsBox);
    await store.saveCards([]);
    await settings.putAll({
      'mono_account_id': 'old',
      'mono_lumina_account_id': 'acc_mono_old',
      'mono_pan': '•• 9999',
      'mono_last_sync_ms': now.millisecondsSinceEpoch,
    });

    await DataMigrations.run();

    final card = store.cards.single;
    expect((
      card.cardId,
      card.accountId,
      card.pan
    ), (
      'old',
      'acc_mono_old',
      '•• 9999',
    ));
    expect(card.lastSync, now);
    expect(settings.containsKey('mono_account_id'), isFalse);
  });
}
