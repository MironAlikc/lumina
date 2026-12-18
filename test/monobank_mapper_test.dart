import 'package:flutter_test/flutter_test.dart';
import 'package:lumina/features/bank_sync/domain/mcc_category_mapper.dart';
import 'package:lumina/features/bank_sync/domain/mono_models.dart';
import 'package:lumina/features/bank_sync/domain/mono_statement_mapper.dart';
import 'package:lumina/features/transactions/domain/entities/history_expense.dart';

MonoStatementItem _item(
  String id,
  int amount, {
  int mcc = 5411,
  String description = 'АТБ',
  int time = 1764936000, // 2025-12-05 12:00 UTC
}) =>
    MonoStatementItem(
      id: id,
      time: time,
      description: description,
      mcc: mcc,
      amount: amount,
      balance: 1000000,
    );

void main() {
  const mapper = MonoStatementMapper();

  test('spending becomes an expense in kopecks-precise UAH', () {
    final r = mapper(
      items: [_item('a', -12345)],
      luminaAccountId: 'acc_mono_x',
      existingIds: const {},
    ).single;
    expect(r.id, 'mono_a');
    expect(r.price, 123.45);
    expect(r.type, 'expense');
    expect(r.category, 'cat_food');
    expect(r.productName, 'АТБ');
    expect(r.accountId, 'acc_mono_x');
    expect(
      r.date.toUtc(),
      DateTime.utc(2025, 12, 5, 12),
    );
  });

  test('incoming money becomes income without a guessed category', () {
    final r = mapper(
      items: [_item('b', 2000000, mcc: 4829, description: 'Від Іван')],
      luminaAccountId: 'acc',
      existingIds: const {},
    ).single;
    expect(r.type, 'income');
    expect(r.price, 20000);
    expect(r.category, '');
  });

  test('already imported operations are skipped (no duplicates)', () {
    final rs = mapper(
      items: [_item('a', -100), _item('b', -200)],
      luminaAccountId: 'acc',
      existingIds: const {'mono_a'},
    );
    expect(rs.map((r) => r.id), ['mono_b']);
  });

  test('ATM withdrawals and zero amounts are not spending', () {
    final rs = mapper(
      items: [_item('atm', -50000, mcc: 6011), _item('z', 0)],
      luminaAccountId: 'acc',
      existingIds: const {},
    );
    expect(rs, isEmpty);
  });

  test('empty description falls back to the bank name', () {
    final r = mapper(
      items: [_item('c', -100, description: '  ')],
      luminaAccountId: 'acc',
      existingIds: const {},
    ).single;
    expect(r.productName, 'Monobank');
  });

  group('MCC → category', () {
    test('known codes', () {
      expect(MccCategoryMapper.categoryFor(5812), 'cat_food');
      expect(MccCategoryMapper.categoryFor(4121), 'cat_transport'); // taxi
      expect(MccCategoryMapper.categoryFor(5541), 'cat_transport'); // fuel
      expect(MccCategoryMapper.categoryFor(3005), 'cat_transport'); // airline
      expect(MccCategoryMapper.categoryFor(4900), 'cat_housing');
      expect(MccCategoryMapper.categoryFor(5815), 'cat_entertainment');
      expect(MccCategoryMapper.categoryFor(5651), 'cat_shopping');
      expect(MccCategoryMapper.categoryFor(5912), 'cat_shopping');
    });

    test('unknown codes stay uncategorised instead of guessed', () {
      expect(MccCategoryMapper.categoryFor(4829), '');
      expect(MccCategoryMapper.categoryFor(9999), '');
    });
  });

  test('card short pan uses the last 4 digits', () {
    const a = MonoAccount(
      id: 'x',
      balance: 0,
      currencyCode: 980,
      maskedPan: ['537541******1234'],
      type: 'black',
    );
    expect(a.shortPan, '•• 1234');
  });

  test('a merchant the user re-categorised keeps that category', () {
    final learned = MonoStatementMapper.learnCategories([
      HistoryExpense(
        id: 'mono_old',
        date: DateTime(2025, 12, 1),
        productName: 'АТБ',
        price: 50,
        isSynced: false,
        category: 'cat_shopping',
        type: 'expense',
      ),
    ]);
    final r = mapper(
      items: [_item('c', -500, description: '  атб ')],
      luminaAccountId: 'acc',
      existingIds: const {},
      learnedCategories: learned,
    ).single;
    expect(r.category, 'cat_shopping');
  });

  test('the newest choice for a merchant wins', () {
    HistoryExpense e(DateTime d, String cat) => HistoryExpense(
          id: '${d.day}',
          date: d,
          productName: 'Сільпо',
          price: 1,
          isSynced: false,
          category: cat,
          type: 'expense',
        );
    final learned = MonoStatementMapper.learnCategories([
      e(DateTime(2025, 12, 3), 'cat_food'),
      e(DateTime(2025, 12, 1), 'cat_shopping'),
    ]);
    expect(learned['сільпо'], 'cat_food');
  });
}
