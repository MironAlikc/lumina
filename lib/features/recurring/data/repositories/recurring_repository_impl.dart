import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';
import 'package:lumina/core/database/hive_client.dart';
import 'package:lumina/core/utils/money.dart';
import 'package:lumina/features/recurring/data/models/recurring_expense_model.dart';
import 'package:lumina/features/recurring/domain/entities/recurring_expense.dart';
import 'package:lumina/features/recurring/domain/repositories/recurring_repository.dart';
import 'package:lumina/features/transactions/data/models/history_expense_model.dart';
import 'package:uuid/uuid.dart';

class RecurringRepositoryImpl implements IRecurringRepository {
  static const String boxName = HiveClient.recurringBox;
  static const int _maxCatchUpMonths = 12;

  bool _running = false;

  Box<RecurringExpenseModel> get _box =>
      Hive.box<RecurringExpenseModel>(boxName);

  List<RecurringExpense> _readAll() => [
        for (final model in _box.values) model.toEntity(),
      ];

  @override
  Future<List<RecurringExpense>> getRecurring() async => _readAll();

  @override
  Stream<List<RecurringExpense>> watchRecurring() async* {
    yield _readAll();
    await for (final _ in _box.watch()) {
      yield _readAll();
    }
  }

  @override
  String transactionId(String recurringId, int year, int month) {
    return const Uuid()
        .v5(Namespace.url.value, 'lumina:$recurringId:$year-$month');
  }

  @override
  Future<void> checkAndProcessRecurring(
    Future<void> Function(HistoryExpenseModel) onAddTransaction,
  ) async {
    if (_running) return;
    _running = true;
    try {
      final history = Hive.isBoxOpen(HiveClient.historyBox)
          ? Hive.box<HistoryExpenseModel>(HiveClient.historyBox)
          : null;
      final now = DateTime.now();

      for (final recurring in _box.values.toList()) {
        await _processTemplate(
          history: history,
          recurring: recurring,
          now: now,
          onAddTransaction: onAddTransaction,
        );
      }
    } catch (e, st) {
      debugPrint('Error checking recurring payments: $e\n$st');
    } finally {
      _running = false;
    }
  }

  List<(int, int)> _dueMonths(RecurringExpenseModel r, DateTime now) {
    int year;
    int month;
    if (r.lastProcessedYear <= 0 || r.lastProcessedMonth <= 0) {
      year = now.year;
      month = now.month;
    } else {
      year = r.lastProcessedYear;
      month = r.lastProcessedMonth + 1;
      if (month > 12) {
        month = 1;
        year++;
      }
    }

    final months = <(int, int)>[];
    while (year < now.year || (year == now.year && month <= now.month)) {
      months.add((year, month));
      month++;
      if (month > 12) {
        month = 1;
        year++;
      }
    }
    return months.length > _maxCatchUpMonths
        ? months.sublist(months.length - _maxCatchUpMonths)
        : months;
  }

  Future<void> _processTemplate({
    required Box<HistoryExpenseModel>? history,
    required RecurringExpenseModel recurring,
    required DateTime now,
    required Future<void> Function(HistoryExpenseModel) onAddTransaction,
  }) async {
    for (final (year, month) in _dueMonths(recurring, now)) {
      final lastDay = DateTime(year, month + 1, 0).day;
      final dueDay = recurring.dayOfMonth.clamp(1, lastDay);

      if (year == now.year && month == now.month && now.day < dueDay) break;

      final id = transactionId(recurring.id, year, month);

      try {
        if (history == null || !history.containsKey(id)) {
          await onAddTransaction(
            HistoryExpenseModel(
              id: id,
              date: DateTime(year, month, dueDay),
              productName: recurring.productName,
              price: recurring.price,
              categoryId: recurring.categoryId,
              type: recurring.isIncome
                  ? TransactionType.income
                  : TransactionType.expense,
              accountId: recurring.accountId,
            ),
          );
        }

        final current = _box.get(recurring.id);
        if (current == null) return;
        await _box.put(
          current.id,
          current.copyWith(lastProcessedMonth: month, lastProcessedYear: year),
        );
      } catch (e, st) {
        debugPrint(
          'Recurring ${recurring.id} failed for $year-$month: $e\n$st',
        );
        return;
      }
    }
  }

  void _validate(String name, double amount) {
    if (name.isEmpty || amount <= 0) {
      throw ArgumentError('Recurring payment needs a name and positive amount');
    }
  }

  @override
  Future<void> addRecurring({
    required String productName,
    required double price,
    required String categoryId,
    required bool isIncome,
    required int dayOfMonth,
    String? accountId,
  }) async {
    final name = productName.trim();
    final amount = Money.round2(price);
    _validate(name, amount);

    // If this month's due day has already passed, the user has most likely
    // paid it and entered it by hand: start from next month instead of
    // creating a duplicate dated in the past.
    final now = DateTime.now();
    final day = dayOfMonth.clamp(1, 31);
    final lastDay = DateTime(now.year, now.month + 1, 0).day;
    final passed = day.clamp(1, lastDay) < now.day;

    final item = RecurringExpenseModel(
      id: const Uuid().v4(),
      productName: name,
      price: amount,
      categoryId: categoryId,
      isIncome: isIncome,
      dayOfMonth: day,
      typeName: isIncome ? 'income' : 'expense',
      lastProcessedMonth: passed ? now.month : 0,
      lastProcessedYear: passed ? now.year : 0,
      accountId: accountId,
    );
    await _box.put(item.id, item);
  }

  @override
  Future<void> update({
    required String id,
    required String productName,
    required double price,
    required String categoryId,
    required bool isIncome,
    required int dayOfMonth,
    String? accountId,
  }) async {
    final existing = _box.get(id);
    if (existing == null) return;

    final name = productName.trim();
    final amount = Money.round2(price);
    _validate(name, amount);

    await _box.put(
      id,
      RecurringExpenseModel(
        id: id,
        productName: name,
        price: amount,
        categoryId: categoryId,
        isIncome: isIncome,
        dayOfMonth: dayOfMonth.clamp(1, 31),
        typeName: isIncome ? 'income' : 'expense',
        lastProcessedMonth: existing.lastProcessedMonth,
        lastProcessedYear: existing.lastProcessedYear,
        accountId: accountId,
      ),
    );
  }

  @override
  Future<void> delete(String id) => _box.delete(id);

  @override
  Future<void> restore(RecurringExpense item) {
    final model = RecurringExpenseModel.fromEntity(item);
    return _box.put(model.id, model);
  }
}
