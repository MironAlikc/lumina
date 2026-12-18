import 'package:lumina/features/budgets/domain/entities/budget.dart';
import 'package:lumina/features/transactions/domain/entities/history_expense.dart';

enum BudgetAlertLevel { warning, reached }

/// A budget threshold that a just-saved expense has crossed.
class BudgetAlert {
  const BudgetAlert({
    required this.level,
    required this.spent,
    required this.limit,
    this.categoryId,
  });

  /// `null` means the overall monthly limit, otherwise a category budget.
  final String? categoryId;
  final BudgetAlertLevel level;
  final double spent;
  final double limit;

  bool get isMonthlyLimit => categoryId == null;
  int get percent => limit > 0 ? (spent / limit * 100).floor() : 0;
}

/// Finds the thresholds (80% / 100%) crossed by saving [saved].
///
/// An alert fires only at the moment of crossing: spending that was already
/// above a threshold before this record does not alert again, so the user
/// is warned once, not on every purchase.
class CheckBudgetAlertsUseCase {
  const CheckBudgetAlertsUseCase();

  static const warningShare = 0.8;

  /// Returns alerts ordered by importance: reached before warning,
  /// the monthly limit before a category budget.
  List<BudgetAlert> call({
    required List<HistoryExpense> records,
    required HistoryExpense saved,
    required double monthlyLimit,
    required List<Budget> categoryBudgets,
  }) {
    if (!saved.isExpense || saved.price <= 0) return const [];

    final year = saved.date.year;
    final month = saved.date.month;

    // Spending in that month *before* this record. Excluding its id also
    // handles editing: the old version of the record is not counted twice.
    var totalBefore = 0.0;
    var categoryBefore = 0.0;
    for (final r in records) {
      if (!r.isExpense || r.id == saved.id) continue;
      if (r.date.year != year || r.date.month != month) continue;
      totalBefore += r.price;
      if (r.category == saved.category) categoryBefore += r.price;
    }

    final alerts = <BudgetAlert>[];

    final total = _check(totalBefore, saved.price, monthlyLimit, null);
    if (total != null) alerts.add(total);

    for (final b in categoryBudgets) {
      if (b.categoryId != saved.category ||
          b.year != year ||
          b.month != month) {
        continue;
      }
      final cat =
          _check(categoryBefore, saved.price, b.limitAmount, b.categoryId);
      if (cat != null) alerts.add(cat);
    }

    alerts.sort((a, b) {
      if (a.level != b.level) {
        return a.level == BudgetAlertLevel.reached ? -1 : 1;
      }
      if (a.isMonthlyLimit != b.isMonthlyLimit) {
        return a.isMonthlyLimit ? -1 : 1;
      }
      return 0;
    });
    return alerts;
  }

  static BudgetAlert? _check(
    double before,
    double amount,
    double limit,
    String? categoryId,
  ) {
    if (limit <= 0) return null;
    // Cent precision so float noise cannot fake or hide a crossing.
    final b = (before * 100).round();
    final a = ((before + amount) * 100).round();
    final full = (limit * 100).round();
    final warn = (limit * warningShare * 100).round();

    final BudgetAlertLevel level;
    if (b < full && a >= full) {
      level = BudgetAlertLevel.reached;
    } else if (b < warn && a >= warn) {
      level = BudgetAlertLevel.warning;
    } else {
      return null;
    }
    return BudgetAlert(
      categoryId: categoryId,
      level: level,
      spent: a / 100,
      limit: limit,
    );
  }
}
