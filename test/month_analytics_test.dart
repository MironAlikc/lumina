import 'package:flutter_test/flutter_test.dart';
import 'package:lumina/features/analytics/domain/usecases/calculate_month_analytics.dart';
import 'package:lumina/features/transactions/data/models/history_expense_model.dart';

HistoryExpenseModel _tx(
  String id,
  DateTime date,
  double price,
  String category, {
  TransactionType type = TransactionType.expense,
}) =>
    HistoryExpenseModel(
      id: id,
      date: date,
      productName: id,
      price: price,
      categoryId: category,
      type: type,
    );

void main() {
  const calc = CalculateMonthAnalytics();

  final records = [
    _tx('a', DateTime(2026, 11, 5), 2000, 'food'),
    _tx('b', DateTime(2026, 11, 3), 500, 'shop'),
    _tx('c', DateTime(2026, 10, 10), 1000, 'food'),
    _tx('d', DateTime(2026, 10, 12), 800, 'transport'),
    _tx('e', DateTime(2026, 11, 2), 20000, 'salary',
        type: TransactionType.income),
  ];

  test('per-category amounts carry the previous month for comparison', () {
    final r = calc(
      records: records,
      selected: DateTime(2026, 11),
      now: DateTime(2026, 12, 8),
    );
    final food = r.byCategory.firstWhere((c) => c.categoryId == 'food');
    final shop = r.byCategory.firstWhere((c) => c.categoryId == 'shop');
    expect(food.amount, 2000);
    expect(food.previousAmount, 1000);
    expect(shop.previousAmount, 0);
    expect(r.previousMonthTotal, 1800);
  });

  test('income is never counted as spending', () {
    final r = calc(
      records: records,
      selected: DateTime(2026, 11),
      now: DateTime(2026, 12, 8),
    );
    expect(r.totalSpent, 2500);
    expect(r.byCategory.any((c) => c.categoryId == 'salary'), isFalse);
  });

  test('past month: average over all its days', () {
    final r = calc(
      records: records,
      selected: DateTime(2026, 11),
      now: DateTime(2026, 12, 8),
    );
    expect(r.averagePerDay, closeTo(2500 / 30, 0.01));
  });

  test('current month: average only over days that have passed', () {
    final r = calc(
      records: records,
      selected: DateTime(2026, 11),
      now: DateTime(2026, 11, 5),
    );
    expect(r.averagePerDay, 500); // 2500 / 5
  });

  test('future month: no average', () {
    final r = calc(
      records: records,
      selected: DateTime(2027, 1),
      now: DateTime(2026, 12, 8),
    );
    expect(r.averagePerDay, 0);
    expect(r.totalSpent, 0);
  });

  test('month in progress is compared with the same days of last month', () {
    final r = calc(
      records: [
        _tx('nov-early', DateTime(2026, 11, 3), 400, 'food'),
        _tx('nov-late', DateTime(2026, 11, 20), 5000, 'food'),
        _tx('dec', DateTime(2026, 12, 2), 500, 'food'),
      ],
      selected: DateTime(2026, 12),
      now: DateTime(2026, 12, 8),
    );
    // Dec 1–8 (500) vs Nov 1–8 (400), not vs the whole November (5400).
    expect(r.previousMonthTotal, 400);
    expect(
      r.byCategory.firstWhere((c) => c.categoryId == 'food').previousAmount,
      400,
    );
  });

  test('a finished month is compared with the whole previous month', () {
    final r = calc(
      records: [
        _tx('oct', DateTime(2026, 10, 25), 1000, 'food'),
        _tx('nov', DateTime(2026, 11, 2), 500, 'food'),
      ],
      selected: DateTime(2026, 11),
      now: DateTime(2026, 12, 8),
    );
    expect(r.previousMonthTotal, 1000);
  });
}
