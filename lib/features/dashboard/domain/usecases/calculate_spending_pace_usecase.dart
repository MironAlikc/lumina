import 'package:lumina/features/dashboard/domain/entities/spending_pace.dart';

class CalculateSpendingPaceUseCase {
  const CalculateSpendingPaceUseCase();

  /// Spending above this share of the "even spread" counts as too fast.
  /// 10% headroom so a single bigger purchase does not trigger a warning.
  static const double aheadTolerance = 1.10;

  SpendingPace call({
    required double limit,
    required double spent,
    required int year,
    required int month,
    required DateTime now,
  }) {
    final isCurrentMonth = now.year == year && now.month == month;
    final daysInMonth = DateTime(year, month + 1, 0).day;
    final daysLeft = isCurrentMonth ? daysInMonth - now.day + 1 : 0;

    var safeToSpendToday = 0.0;
    var isAheadOfPlan = false;

    if (limit > 0 && isCurrentMonth) {
      final remaining = limit - spent;
      if (remaining > 0 && daysLeft > 0) {
        safeToSpendToday = (remaining / daysLeft).floorToDouble();
      }
      // Even spread up to and including today.
      final expectedByToday = limit * now.day / daysInMonth;
      isAheadOfPlan = spent <= limit && spent > expectedByToday * aheadTolerance;
    }

    return SpendingPace(
      limit: limit,
      spent: spent,
      isCurrentMonth: isCurrentMonth,
      daysLeft: daysLeft,
      safeToSpendToday: safeToSpendToday,
      isAheadOfPlan: isAheadOfPlan,
    );
  }

  // The daily allowance is a guide, not accounting: whole units read at a
  // glance ("788 ₴", not "788,33 ₴"). Floored, so it never promises more
  // than is really left.
}
