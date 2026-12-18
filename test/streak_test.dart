import 'package:flutter_test/flutter_test.dart';
import 'package:lumina/features/dashboard/domain/usecases/calculate_streak_usecase.dart';
import 'package:lumina/features/transactions/domain/entities/history_expense.dart';

HistoryExpense _expense(DateTime date, double price,
    {String type = 'expense'}) {
  return HistoryExpense(
    id: '${date.toIso8601String()}_$price',
    date: date,
    productName: '',
    price: price,
    isSynced: false,
    category: 'cat_food',
    type: type,
  );
}

void main() {
  const calc = CalculateStreakUseCase();
  // December: 31 days, so a 31 000 limit gives a 1 000 daily norm.
  const limit = 31000.0;

  group('without a limit: days in a row with records', () {
    test('counts today and the days before it', () {
      final s = calc(
        records: [
          _expense(DateTime(2026, 12, 18, 9), 100),
          _expense(DateTime(2026, 12, 17, 9), 100),
          _expense(DateTime(2026, 12, 16, 9), 100),
          _expense(DateTime(2026, 12, 14, 9), 100),
        ],
        limit: 0,
        now: DateTime(2026, 12, 18, 10),
      );
      expect(s.kind, StreakKind.logging);
      expect(s.days, 3);
    });

    test('nothing yet today keeps yesterday\'s streak alive', () {
      final s = calc(
        records: [
          _expense(DateTime(2026, 12, 17, 9), 100),
          _expense(DateTime(2026, 12, 16, 9), 100),
        ],
        limit: 0,
        now: DateTime(2026, 12, 18, 10),
      );
      expect(s.days, 2);
    });
  });

  group('with a limit: days within the daily norm', () {
    final calm = [
      for (var d = 13; d <= 17; d++) _expense(DateTime(2026, 12, d, 12), 500),
    ];

    test('counts up to yesterday during the day', () {
      final s = calc(
        records: calm,
        limit: limit,
        now: DateTime(2026, 12, 18, 10),
      );
      expect(s.kind, StreakKind.budget);
      expect(s.days, 5);
      expect(s.start, DateTime(2026, 12, 13));
    });

    test('today joins in the evening', () {
      final s = calc(
        records: calm,
        limit: limit,
        now: DateTime(2026, 12, 18, 21),
      );
      expect(s.days, 6);
    });

    test('an overspent day ends the streak', () {
      final s = calc(
        records: [...calm, _expense(DateTime(2026, 12, 15, 18), 800)],
        limit: limit,
        now: DateTime(2026, 12, 18, 10),
      );
      expect(s.days, 2); // 16 and 17
    });

    test('overspending today breaks it at once; income does not count', () {
      final s = calc(
        records: [
          ...calm,
          _expense(DateTime(2026, 12, 18, 9), 1200),
          _expense(DateTime(2026, 12, 17, 9), 5000, type: 'income'),
        ],
        limit: limit,
        now: DateTime(2026, 12, 18, 10),
      );
      expect(s.days, 0);
    });
  });
}
