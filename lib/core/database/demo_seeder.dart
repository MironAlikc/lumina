import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:lumina/core/database/hive_client.dart';
import 'package:lumina/features/accounts/data/models/account_model.dart';
import 'package:lumina/features/budgets/data/models/budget_model.dart';
import 'package:lumina/features/goals/data/models/goal_expense_model.dart';
import 'package:lumina/features/transactions/data/models/history_expense_model.dart';

/// Debug only: fills an EMPTY store with realistic demo data for store
/// screenshots. Run with `--dart-define=LUMINA_DEMO=true`.
/// Ignored in release builds and never touches existing user data.
abstract final class DemoSeeder {
  static const _enabled = bool.fromEnvironment('LUMINA_DEMO');
  static const _doneKey = 'demo_seeded_v2';

  static Future<void> run() async {
    if (!kDebugMode) return;
    if (!_enabled) {
      debugPrint('DemoSeeder: off (run with --dart-define=LUMINA_DEMO=true)');
      return;
    }
    final settings = Hive.box<dynamic>(HiveClient.settingsBox);
    final history = Hive.box<HistoryExpenseModel>(HiveClient.historyBox);
    if (settings.get(_doneKey) == true) {
      debugPrint('DemoSeeder: already seeded, skipping');
      return;
    }
    // Debug + explicit flag only: start from a clean demo state, even if
    // the simulator already had test records from other months.
    await Future.wait([
      history.clear(),
      Hive.box<BudgetModel>(HiveClient.budgetsBox).clear(),
      Hive.box<GoalExpenseModel>(HiveClient.goalsBox).clear(),
    ]);

    final lang = _lang(settings.get('selected_language'));
    String t(String uk, String ru, String en) =>
        switch (lang) { 'ru' => ru, 'en' => en, _ => uk };

    final now = DateTime.now();
    DateTime day(int daysAgo, int hour, [int minute = 0]) {
      final d = now.subtract(Duration(days: daysAgo));
      return DateTime(d.year, d.month, d.day, hour, minute);
    }

    // Accounts: final balances, consistent enough for screenshots.
    final accounts = Hive.box<AccountModel>(HiveClient.accountsBox);
    await accounts.putAll({
      'acc_card': AccountModel(
        id: 'acc_card',
        name: t('Картка', 'Карта', 'Card'),
        balance: 24860,
        iconCode: 'credit_card',
        colorValue: 0xFF0D9488,
      ),
      'acc_cash': AccountModel(
        id: 'acc_cash',
        name: t('Готівка', 'Наличные', 'Cash'),
        balance: 3150,
        iconCode: 'payments',
        colorValue: 0xFFD97706,
      ),
    });
    await settings.put('default_accounts_created', true);

    var n = 0;
    HistoryExpenseModel tx(
      DateTime date,
      String name,
      double price,
      String cat, {
      TransactionType type = TransactionType.expense,
      String acc = 'acc_card',
    }) =>
        HistoryExpenseModel(
          id: 'demo_${n++}',
          date: date,
          productName: name,
          price: price,
          categoryId: cat,
          type: type,
          accountId: acc,
        );

    final d = now.day; // keep current-month items inside this month
    int ago(int x) => x < d ? x : d - 1;
    // Same day numbers in the previous month, so analytics can compare
    // "1–N of this month" with "1–N of last month".
    DateTime prev(int dayOfMonth, int hour) =>
        DateTime(now.year, now.month - 1, dayOfMonth, hour);

    final items = <HistoryExpenseModel>[
      // This month (rent was paid at the end of last month, so the daily
      // allowance on the dashboard looks healthy).
      tx(day(ago(12), 10), t('Зарплата', 'Зарплата', 'Salary'), 42000,
          'cat_salary', type: TransactionType.income),
      tx(day(ago(9), 18), t('Фриланс', 'Фриланс', 'Freelance'), 8500,
          'cat_salary', type: TransactionType.income),
      tx(day(0, 8, 40), t('Кава', 'Кофе', 'Coffee'), 85, 'cat_food',
          acc: 'acc_cash'),
      tx(day(1, 18, 15), t('Сільпо', 'Сильпо', 'Groceries'), 1240,
          'cat_food'),
      tx(day(1, 19, 30), t('Таксі', 'Такси', 'Taxi'), 180, 'cat_transport'),
      tx(day(1, 12), t('Обід', 'Обед', 'Lunch'), 320, 'cat_food'),
      tx(day(ago(2), 20), t('Кіно', 'Кино', 'Cinema'), 420,
          'cat_entertainment'),
      tx(day(ago(3), 9), t('Пальне', 'Топливо', 'Fuel'), 1650,
          'cat_transport'),
      tx(day(ago(4), 17), t('Кросівки', 'Кроссовки', 'Sneakers'), 2890,
          'cat_shopping'),
      tx(day(ago(5), 11), t('АТБ', 'АТБ', 'Supermarket'), 960, 'cat_food',
          acc: 'acc_cash'),
      tx(day(ago(6), 10), t('Комуналка', 'Коммуналка', 'Utilities'), 2350,
          'cat_housing'),
      tx(day(ago(7), 21), t('Netflix', 'Netflix', 'Netflix'), 249,
          'cat_entertainment'),
      tx(day(ago(8), 14), t('Ресторан', 'Ресторан', 'Restaurant'), 1180,
          'cat_food'),
      tx(day(ago(10), 8), t('Метро', 'Метро', 'Metro'), 160,
          'cat_transport', acc: 'acc_cash'),
      tx(day(ago(11), 12), t('Подарунок', 'Подарок', 'Gift'), 1500,
          'cat_shopping'),
      // Previous month
      tx(prev(1, 10), t('Зарплата', 'Зарплата', 'Salary'), 42000,
          'cat_salary', type: TransactionType.income),
      tx(prev(2, 13), t('Сільпо', 'Сильпо', 'Groceries'), 3100,
          'cat_food'),
      tx(prev(4, 9), t('Пальне', 'Топливо', 'Fuel'), 1800, 'cat_transport'),
      tx(prev(6, 18), t('Одяг', 'Одежда', 'Clothes'), 3400, 'cat_shopping'),
      tx(prev(7, 10), t('Комуналка', 'Коммуналка', 'Utilities'), 2400,
          'cat_housing'),
      tx(prev(9, 20), t('Ресторан', 'Ресторан', 'Restaurant'), 2200,
          'cat_food'),
      tx(prev(11, 20), t('Концерт', 'Концерт', 'Concert'), 1200,
          'cat_entertainment'),
      tx(prev(28, 15), t('Оренда', 'Аренда', 'Rent'), 9000, 'cat_housing'),
    ];
    await history.putAll({for (final i in items) i.id: i});

    await settings.put('budget_limit', 35000.0);

    final budgets = Hive.box<BudgetModel>(HiveClient.budgetsBox);
    final limits = {
      'cat_food': 8000.0,
      'cat_transport': 3000.0,
      'cat_shopping': 5000.0,
      'cat_entertainment': 2000.0,
    };
    await budgets.putAll({
      for (final e in limits.entries)
        'demo_budget_${e.key}': BudgetModel(
          id: 'demo_budget_${e.key}',
          categoryId: e.key,
          limitAmount: e.value,
          month: now.month,
          year: now.year,
        ),
    });

    final goals = Hive.box<GoalExpenseModel>(HiveClient.goalsBox);
    final goalList = [
      GoalExpenseModel(
        id: 'demo_goal_trip',
        title: t('Відпустка в Карпатах', 'Отпуск в Карпатах', 'Mountain trip'),
        targetAmount: 30000,
        currentAmount: 21500,
        icon: '✈️',
        colorValue: 0xFF0D9488,
      ),
      GoalExpenseModel(
        id: 'demo_goal_laptop',
        title: t('Новий ноутбук', 'Новый ноутбук', 'New laptop'),
        targetAmount: 55000,
        currentAmount: 18200,
        icon: '💻',
        colorValue: 0xFF8B5CF6,
      ),
      GoalExpenseModel(
        id: 'demo_goal_safety',
        title: t('Подушка безпеки', 'Финансовая подушка', 'Emergency fund'),
        targetAmount: 60000,
        currentAmount: 42000,
        icon: '🎯',
        colorValue: 0xFFFF9F43,
      ),
    ];
    await goals.putAll({for (final g in goalList) g.id: g});

    await settings.put(_doneKey, true);
    debugPrint('DemoSeeder: demo data created ($lang)');
  }

  static String _lang(Object? saved) {
    // Store listing is Ukrainian, so demo data defaults to Ukrainian.
    final code = saved is String ? saved : 'uk';
    return const {'uk', 'ru', 'en'}.contains(code) ? code : 'uk';
  }
}
