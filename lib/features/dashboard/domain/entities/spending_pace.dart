/// How the selected month's spending relates to the monthly limit.
///
/// Pure value object: built by [CalculateSpendingPaceUseCase], rendered by
/// the dashboard balance card.
class SpendingPace {
  const SpendingPace({
    required this.limit,
    required this.spent,
    required this.isCurrentMonth,
    required this.daysLeft,
    required this.safeToSpendToday,
    required this.isAheadOfPlan,
  });

  /// Monthly limit; `0` means no limit is set.
  final double limit;

  /// Expenses in the selected month.
  final double spent;

  /// Daily allowance and pace only make sense for the month we are in.
  final bool isCurrentMonth;

  /// Days left in the current month, today included (0 for other months).
  final int daysLeft;

  /// What can still be spent per day to stay within the limit
  /// (0 when the limit is used up or the month is not the current one).
  final double safeToSpendToday;

  /// Spending is noticeably ahead of an even spread of the limit.
  final bool isAheadOfPlan;

  bool get hasLimit => limit > 0;
  bool get isOverLimit => hasLimit && spent > limit;
  double get remaining => hasLimit ? limit - spent : 0;
  double get ratio => hasLimit ? spent / limit : 0;
}
