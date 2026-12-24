import 'package:lumina/features/transactions/domain/entities/history_expense.dart';

/// Money moved between the user's own cards reaches Lumina twice: as an
/// expense of one card and as income of the other. Pairs both sides so they
/// can become one transfer instead of inflating spending and income.
abstract final class OwnTransferMatcher {
  /// The bank posts both sides almost at once.
  static const _maxDelay = Duration(minutes: 2);

  /// Id of the [incoming] record → the [stored] record of the other card.
  ///
  /// [incoming]: new person-to-person operations of one card.
  /// [stored]: imported records of linked cards. Those with a category are
  /// purchases, or were sorted by the user, and are left alone.
  static Map<String, HistoryExpense> match({
    required Iterable<HistoryExpense> incoming,
    required Iterable<HistoryExpense> stored,
  }) {
    final candidates = [
      for (final r in stored)
        if (!r.isTransfer && r.category.isEmpty) r,
    ];
    final result = <String, HistoryExpense>{};
    for (final record in incoming) {
      final index = candidates.indexWhere(
        (c) =>
            c.accountId != record.accountId &&
            c.type != record.type &&
            c.price == record.price &&
            c.date.difference(record.date).abs() <= _maxDelay,
      );
      if (index >= 0) result[record.id] = candidates.removeAt(index);
    }
    return result;
  }
}
