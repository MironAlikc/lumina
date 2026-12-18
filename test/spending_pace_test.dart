import 'package:flutter_test/flutter_test.dart';
import 'package:lumina/features/dashboard/domain/usecases/calculate_spending_pace_usecase.dart';

void main() {
  const calc = CalculateSpendingPaceUseCase();

  test(
      'daily allowance splits what is left over remaining days, today included',
      () {
    // 8 Dec 2026: 31 - 8 + 1 = 24 days left.
    final p = calc(
      limit: 25000,
      spent: 1000,
      year: 2026,
      month: 12,
      now: DateTime(2026, 12, 8, 15),
    );
    expect(p.isCurrentMonth, isTrue);
    expect(p.daysLeft, 24);
    expect(p.safeToSpendToday, 1000); // 24000 / 24
    expect(p.isAheadOfPlan, isFalse);
  });

  test('last day of month: everything left is for today', () {
    final p = calc(
      limit: 3000,
      spent: 1000,
      year: 2026,
      month: 2,
      now: DateTime(2026, 2, 28),
    );
    expect(p.daysLeft, 1);
    expect(p.safeToSpendToday, 2000);
  });

  test('allowance is floored to whole units, never rounded up', () {
    final p = calc(
      limit: 100,
      spent: 0,
      year: 2026,
      month: 12,
      now: DateTime(2026, 12, 29), // 3 days left -> 33.333..
    );
    expect(p.safeToSpendToday, 33);
  });

  test('over the limit: no allowance, no pace warning, flagged as over', () {
    final p = calc(
      limit: 1000,
      spent: 1200,
      year: 2026,
      month: 12,
      now: DateTime(2026, 12, 10),
    );
    expect(p.isOverLimit, isTrue);
    expect(p.safeToSpendToday, 0);
    expect(p.isAheadOfPlan, isFalse);
    expect(p.remaining, -200);
  });

  test('spending faster than an even spread is flagged', () {
    // Day 5 of 31 with limit 31000 -> expected ~5000; 7000 is >10% ahead.
    final p = calc(
      limit: 31000,
      spent: 7000,
      year: 2026,
      month: 12,
      now: DateTime(2026, 12, 5),
    );
    expect(p.isAheadOfPlan, isTrue);
  });

  test('a little above plan is tolerated', () {
    final p = calc(
      limit: 31000,
      spent: 5400, // expected 5000, within 10%
      year: 2026,
      month: 12,
      now: DateTime(2026, 12, 5),
    );
    expect(p.isAheadOfPlan, isFalse);
  });

  test('other months: no daily allowance and no pace', () {
    final p = calc(
      limit: 25000,
      spent: 9200,
      year: 2026,
      month: 11,
      now: DateTime(2026, 12, 8),
    );
    expect(p.isCurrentMonth, isFalse);
    expect(p.daysLeft, 0);
    expect(p.safeToSpendToday, 0);
    expect(p.isAheadOfPlan, isFalse);
    expect(p.ratio, closeTo(0.368, 0.001));
  });

  test('no limit: nothing to compute', () {
    final p = calc(
      limit: 0,
      spent: 500,
      year: 2026,
      month: 12,
      now: DateTime(2026, 12, 8),
    );
    expect(p.hasLimit, isFalse);
    expect(p.safeToSpendToday, 0);
    expect(p.ratio, 0);
  });

  test("today's spending comes out of today's allowance in full", () {
    // 9 Dec: 23 days left. 7 000 spent before today, 500 today.
    // Allowance at the start of the day: (20000 - 7000) / 23 = 565.2;
    // after the 500 purchase 65 is left for today.
    final p = calc(
      limit: 20000,
      spent: 7500,
      spentToday: 500,
      year: 2026,
      month: 12,
      now: DateTime(2026, 12, 9, 23),
    );
    expect(p.safeToSpendToday, 65);
  });

  test('overspending today leaves nothing for today, not a negative', () {
    final p = calc(
      limit: 20000,
      spent: 8000,
      spentToday: 1500,
      year: 2026,
      month: 12,
      now: DateTime(2026, 12, 9),
    );
    expect(p.safeToSpendToday, 0);
  });
}
