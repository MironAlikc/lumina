import 'package:lumina/features/transactions/domain/entities/history_expense.dart';

enum StreakKind {
  /// Days in a row spent within the daily norm (limit / days in month).
  budget,

  /// Days in a row with at least one record (no limit set).
  logging,
}

class Streak {
  const Streak({required this.kind, required this.days, this.start});

  final StreakKind kind;
  final int days;

  /// First day of the streak; identifies it for one-time celebrations.
  final DateTime? start;
}

/// Counts the current streak from stored records.
///
/// With a limit, a day counts when its expenses do not exceed the daily
/// norm. Today joins the streak in the evening (from [eveningHour]), but
/// overspending today breaks it at once. Days before the first record
/// never count: an empty past is not a success.
class CalculateStreakUseCase {
  const CalculateStreakUseCase();

  static const eveningHour = 20;
  static const _maxDays = 400;

  Streak call({
    required List<HistoryExpense> records,
    required double limit,
    required DateTime now,
  }) {
    final kind = limit > 0 ? StreakKind.budget : StreakKind.logging;
    if (records.isEmpty) return Streak(kind: kind, days: 0);

    final today = _day(now);
    final first = records
        .map((r) => _day(r.date))
        .reduce((a, b) => a.isBefore(b) ? a : b);

    if (kind == StreakKind.budget) {
      final spent = <DateTime, double>{};
      for (final r in records) {
        if (!r.isExpense) continue;
        final d = _day(r.date);
        spent[d] = (spent[d] ?? 0) + r.price;
      }
      bool within(DateTime d) {
        final daysInMonth = DateTime(d.year, d.month + 1, 0).day;
        return (spent[d] ?? 0) <= limit / daysInMonth + 0.005;
      }

      if (!within(today)) return Streak(kind: kind, days: 0);
      var day = now.hour >= eveningHour ? today : _previous(today);
      return _count(kind, first, day, within);
    }

    final logged = records.map((r) => _day(r.date)).toSet();
    final day = logged.contains(today) ? today : _previous(today);
    return _count(kind, first, day, logged.contains);
  }

  Streak _count(
    StreakKind kind,
    DateTime first,
    DateTime from,
    bool Function(DateTime) counts,
  ) {
    var day = from;
    var days = 0;
    DateTime? start;
    while (!day.isBefore(first) && days < _maxDays && counts(day)) {
      days++;
      start = day;
      day = _previous(day);
    }
    return Streak(kind: kind, days: days, start: start);
  }

  static DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

  // Calendar arithmetic, not Duration: safe across summer/winter time.
  static DateTime _previous(DateTime d) => DateTime(d.year, d.month, d.day - 1);
}
