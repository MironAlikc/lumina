class DashboardSummary {
  const DashboardSummary({
    required this.balance,
    required this.income,
    required this.expenses,
    required this.budgetLimit,
  });

  final double balance;
  final double income;
  final double expenses;
  final double budgetLimit;

  bool get hasLimit => budgetLimit > 0;
  bool get isOverLimit => hasLimit && expenses > budgetLimit;
  bool get isNegativeBalance => balance < 0;

  double get limitRatio {
    if (!hasLimit) return 0.0;
    return expenses / budgetLimit;
  }

  double get remainingOrOverAmount {
    if (!hasLimit) return 0.0;
    return (expenses - budgetLimit).abs();
  }
}
