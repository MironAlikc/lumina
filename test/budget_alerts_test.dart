import 'package:flutter_test/flutter_test.dart';
import 'package:lumina/features/budgets/domain/entities/budget.dart';
import 'package:lumina/features/budgets/domain/usecases/check_budget_alerts_usecase.dart';
import 'package:lumina/features/transactions/domain/entities/history_expense.dart';

HistoryExpense _e(
  String id,
  double price, {
  String category = 'food',
  String type = 'expense',
  DateTime? date,
}) =>
    HistoryExpense(
      id: id,
      date: date ?? DateTime(2026, 12, 5),
      productName: id,
      price: price,
      isSynced: false,
      category: category,
      type: type,
    );

const _foodBudget = Budget(
  id: 'b',
  categoryId: 'food',
  limitAmount: 1000,
  month: 12,
  year: 2026,
);

void main() {
  const check = CheckBudgetAlertsUseCase();

  test('crossing 80% of the monthly limit warns', () {
    final alerts = check(
      records: [_e('a', 7000, category: 'x')],
      saved: _e('new', 1500, category: 'x'),
      monthlyLimit: 10000,
      categoryBudgets: const [],
    );
    expect(alerts.single.level, BudgetAlertLevel.warning);
    expect(alerts.single.isMonthlyLimit, isTrue);
    expect(alerts.single.percent, 85);
  });

  test('reaching exactly 100% counts as reached', () {
    final alerts = check(
      records: [_e('a', 9000, category: 'x')],
      saved: _e('new', 1000, category: 'x'),
      monthlyLimit: 10000,
      categoryBudgets: const [],
    );
    expect(alerts.single.level, BudgetAlertLevel.reached);
  });

  test('jumping over both thresholds reports only "reached"', () {
    final alerts = check(
      records: const [],
      saved: _e('new', 12000, category: 'x'),
      monthlyLimit: 10000,
      categoryBudgets: const [],
    );
    expect(alerts.single.level, BudgetAlertLevel.reached);
  });

  test('already above a threshold: no repeated alert', () {
    final alerts = check(
      records: [_e('a', 8500, category: 'x')],
      saved: _e('new', 100, category: 'x'),
      monthlyLimit: 10000,
      categoryBudgets: const [],
    );
    expect(alerts, isEmpty);
  });

  test('category budget alerts, other categories do not count', () {
    final alerts = check(
      records: [_e('a', 700), _e('b', 5000, category: 'rent')],
      saved: _e('new', 200),
      monthlyLimit: 0,
      categoryBudgets: const [_foodBudget],
    );
    expect(alerts.single.categoryId, 'food');
    expect(alerts.single.level, BudgetAlertLevel.warning);
  });

  test('monthly limit goes before a category budget at the same level', () {
    final alerts = check(
      records: [_e('a', 790)],
      saved: _e('new', 10),
      monthlyLimit: 1000,
      categoryBudgets: const [_foodBudget],
    );
    expect(alerts.length, 2);
    expect(alerts.first.isMonthlyLimit, isTrue);
  });

  test('editing does not count the old version of the record', () {
    // Record 'a' (700) is edited to 750: before = 0, not 700.
    final alerts = check(
      records: [_e('a', 700)],
      saved: _e('a', 750),
      monthlyLimit: 0,
      categoryBudgets: const [_foodBudget],
    );
    expect(alerts, isEmpty);
  });

  test('income, other months and budgets of other months are ignored', () {
    expect(
      check(
        records: const [],
        saved: _e('i', 5000, type: 'income'),
        monthlyLimit: 1000,
        categoryBudgets: const [],
      ),
      isEmpty,
    );
    expect(
      check(
        records: [_e('old', 9000, date: DateTime(2026, 11, 20))],
        saved: _e('new', 100),
        monthlyLimit: 1000,
        categoryBudgets: const [],
      ),
      isEmpty,
    );
  });
}
