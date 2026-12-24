import 'package:lumina/features/transactions/domain/entities/history_expense.dart';

/// Finds bank operations the user has already recorded by hand, e.g. by
/// scanning the receipt of a purchase paid with the linked card.
///
/// A match needs the same account, direction and day, and an equal amount to
/// the kopeck. Lines of one receipt share their exact date, so they are
/// compared by their sum. Each purchase matches at most one operation: two
/// identical coffees and one receipt leave one coffee to import.
abstract final class BankDuplicateMatcher {
  /// Bank record id → ids of the manual records describing that purchase.
  static Map<String, List<String>> match({
    required Iterable<HistoryExpense> bank,
    required Iterable<HistoryExpense> manual,
  }) {
    final purchases = <(DateTime, String, String?), List<HistoryExpense>>{};
    for (final r in manual) {
      if (r.isTransfer) continue;
      (purchases[(r.date, r.type, r.accountId)] ??= []).add(r);
    }

    final available = <_Key, List<List<String>>>{};
    for (final lines in purchases.values) {
      final total = lines.fold(0, (sum, r) => sum + _minor(r.price));
      (available[_key(lines.first, total)] ??= [])
          .add([for (final r in lines) r.id]);
    }

    final result = <String, List<String>>{};
    for (final op in bank) {
      final same = available[_key(op, _minor(op.price))];
      if (same == null || same.isEmpty) continue;
      result[op.id] = same.removeLast();
    }
    return result;
  }

  static int _minor(double amount) => (amount * 100).round();

  static _Key _key(HistoryExpense r, int amount) => (
        r.accountId,
        r.type,
        DateTime(r.date.year, r.date.month, r.date.day),
        amount,
      );
}

typedef _Key = (String?, String, DateTime, int);
