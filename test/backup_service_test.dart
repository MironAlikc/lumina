import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lumina/core/services/backup_service.dart';
import 'package:lumina/features/transactions/data/models/history_expense_model.dart';

void main() {
  const service = BackupService();

  Map<String, dynamic> validBackup() => {
        'app': 'lumina',
        'format': 1,
        'createdAt': '2026-12-08T15:00:00.000',
        'data': {
          'transactions': [
            {
              'id': 't1',
              'date': '2026-11-05T12:30:00.000',
              'productName': 'Еда',
              'price': 2000,
              'isSynced': false,
              'categoryId': 'cat_food',
              'type': 'expense',
              'categoryName': null,
              'accountId': 'acc1',
              'targetAccountId': null,
            },
          ],
          'accounts': [
            {
              'id': 'acc1',
              'name': 'Карта',
              'balance': 10800.5,
              'iconCode': 'card',
              'colorValue': 4278190080,
              'isSynced': false,
            },
          ],
          'categories': [],
          'goals': [],
          'budgets': [
            {
              'id': 'b1',
              'categoryId': 'cat_food',
              'limitAmount': 5000,
              'month': 11,
              'year': 2026,
            },
          ],
          'recurring': [],
          'settings': {
            'budget_limit': 25000.0,
            'selected_language': 'ru',
            'is_biometric_enabled': true,
          },
        },
      };

  test('parses a valid backup into models', () {
    final s = service.parse(jsonEncode(validBackup()));
    expect(s.transactions.single.id, 't1');
    expect(s.transactions.single.price, 2000.0);
    expect(s.transactions.single.type, TransactionType.expense);
    expect(s.transactions.single.date, DateTime(2026, 11, 5, 12, 30));
    expect(s.accounts.single.balance, 10800.5);
    expect(s.budgets.single.month, 11);
    expect(s.settings['budget_limit'], 25000.0);
  });

  test('device-only settings are never restored', () {
    final s = service.parse(jsonEncode(validBackup()));
    expect(s.settings.containsKey('is_biometric_enabled'), isFalse);
  });

  test('transaction survives a json round trip unchanged', () {
    final original = HistoryExpenseModel(
      id: 'x',
      date: DateTime(2026, 2, 28, 23, 59),
      productName: 'Зарплата',
      price: 20000.99,
      categoryId: 'cat_salary',
      type: TransactionType.income,
      accountId: 'acc1',
    );
    final back = BackupService.transactionFromJson(
      jsonDecode(jsonEncode(BackupService.transactionToJson(original)))
          as Map<String, dynamic>,
    );
    expect(back.id, original.id);
    expect(back.date, original.date);
    expect(back.price, original.price);
    expect(back.type, original.type);
    expect(back.accountId, original.accountId);
  });

  test('rejects text that is not json', () {
    expect(
      () => service.parse('hello'),
      throwsA(isA<BackupFormatException>()),
    );
  });

  test('rejects json from another app', () {
    expect(
      () => service.parse(jsonEncode({'app': 'other', 'format': 1})),
      throwsA(isA<BackupFormatException>()),
    );
  });

  test('rejects a backup from a newer app version', () {
    final b = validBackup()..['format'] = BackupService.formatVersion + 1;
    expect(
      () => service.parse(jsonEncode(b)),
      throwsA(
        isA<BackupFormatException>()
            .having((e) => e.reason, 'reason', 'newer app version'),
      ),
    );
  });

  test('one broken record rejects the whole file', () {
    final b = validBackup();
    ((b['data'] as Map)['transactions'] as List).add({'id': 't2'});
    expect(
      () => service.parse(jsonEncode(b)),
      throwsA(isA<BackupFormatException>()),
    );
  });

  test('unknown transaction type is rejected, not guessed', () {
    final b = validBackup();
    (((b['data'] as Map)['transactions'] as List).first as Map)['type'] =
        'refund';
    expect(
      () => service.parse(jsonEncode(b)),
      throwsA(isA<BackupFormatException>()),
    );
  });
}
