import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:lumina/features/accounts/data/models/account_model.dart';
import 'package:lumina/features/transactions/data/models/history_expense_model.dart';

/// Writes records the way app versions with cloud sync did: with the extra
/// `isSynced` flag in field 4.
class _OldExpenseAdapter extends HistoryExpenseModelAdapter {
  @override
  void write(BinaryWriter writer, HistoryExpenseModel obj) => writer
    ..writeByte(10)
    ..writeByte(0)
    ..write(obj.id)
    ..writeByte(1)
    ..write(obj.date)
    ..writeByte(2)
    ..write(obj.productName)
    ..writeByte(3)
    ..write(obj.price)
    ..writeByte(4)
    ..write(true)
    ..writeByte(5)
    ..write(obj.categoryId)
    ..writeByte(6)
    ..write(obj.type)
    ..writeByte(7)
    ..write(obj.categoryName)
    ..writeByte(8)
    ..write(obj.accountId)
    ..writeByte(9)
    ..write(obj.targetAccountId);
}

/// The same for accounts, where the flag was field 5.
class _OldAccountAdapter extends AccountModelAdapter {
  @override
  void write(BinaryWriter writer, AccountModel obj) => writer
    ..writeByte(6)
    ..writeByte(0)
    ..write(obj.id)
    ..writeByte(1)
    ..write(obj.name)
    ..writeByte(2)
    ..write(obj.balance)
    ..writeByte(3)
    ..write(obj.iconCode)
    ..writeByte(4)
    ..write(obj.colorValue)
    ..writeByte(5)
    ..write(false);
}

void main() {
  test('records saved by older versions are read in full', () async {
    final dir = await Directory.systemTemp.createTemp('lumina_compat_test');
    addTearDown(() async {
      await Hive.close();
      await dir.delete(recursive: true);
    });
    Hive.init(dir.path);
    Hive
      ..registerAdapter(TransactionTypeAdapter())
      ..registerAdapter<HistoryExpenseModel>(_OldExpenseAdapter())
      ..registerAdapter<AccountModel>(_OldAccountAdapter());

    final date = DateTime(2026, 12, 5, 12, 30);
    await (await Hive.openBox<HistoryExpenseModel>('h')).put(
      'a',
      HistoryExpenseModel(
        id: 'a',
        date: date,
        productName: 'Хліб',
        price: 32.5,
        categoryId: 'cat_transfer',
        type: TransactionType.transfer,
        accountId: 'from',
        targetAccountId: 'to',
      ),
    );
    await (await Hive.openBox<AccountModel>('acc')).put(
      'x',
      AccountModel(
        id: 'x',
        name: 'Картка',
        balance: 10800.5,
        iconCode: 'credit_card',
        colorValue: 7,
      ),
    );
    await Hive.close();

    Hive
      ..registerAdapter<HistoryExpenseModel>(
        HistoryExpenseModelAdapter(),
        override: true,
      )
      ..registerAdapter<AccountModel>(AccountModelAdapter(), override: true);
    final r = (await Hive.openBox<HistoryExpenseModel>('h')).get('a')!;
    expect(
      (r.id, r.date, r.productName, r.price, r.categoryId, r.type),
      ('a', date, 'Хліб', 32.5, 'cat_transfer', TransactionType.transfer),
    );
    expect((r.accountId, r.targetAccountId), ('from', 'to'));
    final a = (await Hive.openBox<AccountModel>('acc')).get('x')!;
    expect(
      (a.id, a.name, a.balance, a.iconCode, a.colorValue),
      ('x', 'Картка', 10800.5, 'credit_card', 7),
    );
  });
}
