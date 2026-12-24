import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lumina/core/di/injection_container.dart';
import 'package:lumina/features/accounts/domain/entities/account.dart';
import 'package:lumina/features/accounts/domain/repositories/account_repository.dart';
import 'package:lumina/features/accounts/presentation/cubits/account_cubit.dart';
import 'package:lumina/features/bank_sync/data/monobank_api.dart';
import 'package:lumina/features/bank_sync/data/monobank_store.dart';
import 'package:lumina/features/bank_sync/data/monobank_sync_service.dart';
import 'package:lumina/features/bank_sync/domain/mono_card_link.dart';
import 'package:lumina/features/bank_sync/presentation/monobank_screen.dart';
import 'package:lumina/features/pro/data/pro_service.dart';
import 'package:lumina/features/pro/presentation/pro_cubit.dart';
import 'package:lumina/features/settings/presentation/cubits/currency_cubit.dart';
import 'package:lumina/features/transactions/data/repositories/history_repository_impl.dart';
import 'package:lumina/l10n/app_localizations.dart';

/// In memory: real storage does not finish inside a widget test.
class _MemoryStore extends MonobankStore {
  String? token;
  @override
  List<MonoCardLink> cards = [];
  @override
  DateTime? lastCall;

  @override
  Future<String?> readToken() async => token;
  @override
  Future<void> writeToken(String value) async => token = value;
  @override
  Future<void> saveCards(List<MonoCardLink> value) async => cards = value;
  @override
  Future<void> setLastCall(DateTime t) async => lastCall = t;
}

class _MemoryAccounts implements IAccountRepository {
  final _accounts = <Account>[];

  @override
  Future<List<Account>> loadAccounts() async => [..._accounts];
  @override
  Future<List<Account>> addAccount(Account account) async =>
      [..._accounts..add(account)];
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  testWidgets('all cards are offered selected and the chosen ones connected',
      (tester) async {
    Map<String, Object> card(String id, String pan, int balance) => {
          'id': id,
          'balance': balance,
          'currencyCode': 980,
          'maskedPan': [pan],
          'type': 'black',
        };
    final store = _MemoryStore();
    final service = MonobankSyncService(
      historyRepository: HistoryRepositoryImpl(),
      store: store,
      api: MonobankApi(
        client: MockClient(
          (_) async => http.Response(
            jsonEncode({
              'accounts': [
                card('black', '5375******1111', 150050),
                card('white', '5375******2222', 20000),
                card('fop', '5375******3333', 0),
              ],
            }),
            200,
          ),
        ),
      ),
    );
    sl.registerSingleton<MonobankSyncService>(service);
    addTearDown(sl.reset);
    final accounts = AccountCubit(_MemoryAccounts());
    final pro = ProCubit(ProService());
    await tester.pump();
    pro.markPro();

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider.value(value: accounts),
          BlocProvider.value(value: pro),
          BlocProvider(create: (_) => CurrencyCubit()),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: MonobankScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'token');
    await tester.pump();
    await tester.tap(find.text('Connect'));
    await tester.pumpAndSettle();

    final boxes = tester.widgetList<CheckboxListTile>(
      find.byType(CheckboxListTile),
    );
    expect(boxes.map((b) => b.value), [true, true, true]);

    await tester.tap(find.text('Monobank •• 3333'));
    await tester.pump();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(store.cards.map((c) => c.cardId), ['black', 'white']);
    expect(accounts.state.accounts.map((a) => a.balance), [1500.5, 200]);
    expect(find.text('Monobank •• 1111'), findsOneWidget);
    expect(find.text('Monobank •• 2222'), findsOneWidget);
    expect(find.text('Monobank •• 3333'), findsNothing);

    // Stops the cooldown countdown.
    await tester.pumpWidget(const SizedBox());
  });
}
