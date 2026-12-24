import 'package:flutter_test/flutter_test.dart';
import 'package:lumina/features/bank_sync/domain/bank_duplicate_matcher.dart';
import 'package:lumina/features/transactions/domain/entities/history_expense.dart';

HistoryExpense _record(
  String id,
  double price, {
  int day = 5,
  int hour = 12,
  String type = 'expense',
  String account = 'acc_mono_x',
}) =>
    HistoryExpense(
      id: id,
      date: DateTime(2026, 12, day, hour),
      productName: id,
      price: price,
      category: '',
      type: type,
      accountId: account,
    );

void main() {
  test('receipt lines are matched by their sum', () {
    expect(
      BankDuplicateMatcher.match(
        bank: [_record('mono_a', 78.4, hour: 13)],
        manual: [_record('bread', 32.5), _record('milk', 45.9)],
      ),
      {
        'mono_a': ['bread', 'milk'],
      },
    );
  });

  test('one receipt line never swallows another purchase', () {
    expect(
      BankDuplicateMatcher.match(
        bank: [_record('mono_a', 32.5)],
        manual: [_record('bread', 32.5), _record('milk', 45.9)],
      ),
      isEmpty,
    );
  });

  test('one manual record matches only one of two equal operations', () {
    expect(
      BankDuplicateMatcher.match(
        bank: [_record('mono_a', 60), _record('mono_b', 60, hour: 18)],
        manual: [_record('coffee', 60)],
      ),
      hasLength(1),
    );
  });

  test('another day, account, direction or amount is another purchase', () {
    expect(
      BankDuplicateMatcher.match(
        bank: [_record('mono_a', 60)],
        manual: [
          _record('day', 60, day: 6),
          _record('account', 60, account: 'acc_cash'),
          _record('income', 60, type: 'income'),
          _record('amount', 60.01, hour: 9),
        ],
      ),
      isEmpty,
    );
  });
}
