import 'package:hive/hive.dart';
import 'package:lumina/core/database/hive_client.dart';
import 'package:lumina/core/utils/money.dart';
import 'package:lumina/features/budgets/data/models/budget_model.dart';
import 'package:lumina/features/budgets/domain/entities/budget.dart';
import 'package:lumina/features/budgets/domain/repositories/budget_repository.dart';
import 'package:uuid/uuid.dart';

class BudgetRepositoryImpl implements IBudgetRepository {
  static const String boxName = HiveClient.budgetsBox;

  Box<BudgetModel> get _box => Hive.box<BudgetModel>(boxName);

  BudgetModel? _findModel({
    required String categoryId,
    required int month,
    required int year,
  }) {
    for (final b in _box.values) {
      if (b.categoryId == categoryId && b.month == month && b.year == year) {
        return b;
      }
    }
    return null;
  }

  List<Budget> _queryMonth({required int month, required int year}) {
    return [
      for (final b in _box.values)
        if (b.month == month && b.year == year) b.toEntity(),
    ];
  }

  @override
  Future<List<Budget>> getBudgetsForMonth({
    required int month,
    required int year,
  }) async {
    return _queryMonth(month: month, year: year);
  }

  @override
  Stream<List<Budget>> watchBudgetsForMonth({
    required int month,
    required int year,
  }) async* {
    yield _queryMonth(month: month, year: year);
    await for (final _ in _box.watch()) {
      yield _queryMonth(month: month, year: year);
    }
  }

  @override
  Future<void> setBudget({
    required String categoryId,
    required double limitAmount,
    required int month,
    required int year,
  }) async {
    final limit = Money.round2(limitAmount);
    if (limit <= 0 || month < 1 || month > 12 || categoryId.isEmpty) {
      throw ArgumentError('Invalid budget');
    }

    final existing = _findModel(
      categoryId: categoryId,
      month: month,
      year: year,
    );
    if (existing != null) {
      await _box.put(existing.id, existing.copyWith(limitAmount: limit));
      return;
    }

    final budget = BudgetModel(
      id: const Uuid().v4(),
      categoryId: categoryId,
      limitAmount: limit,
      month: month,
      year: year,
    );
    await _box.put(budget.id, budget);
  }

  @override
  Future<void> deleteBudget(String id) => _box.delete(id);

  @override
  Future<void> restoreBudget(Budget budget) {
    final model = BudgetModel.fromEntity(budget);
    return _box.put(model.id, model);
  }

  @override
  Future<int> copyFromPreviousMonth({
    required int month,
    required int year,
  }) async {
    final prev = DateTime(year, month - 1);
    final additions = <String, BudgetModel>{};

    for (final b in _box.values) {
      if (b.month != prev.month || b.year != prev.year) continue;
      if (_findModel(categoryId: b.categoryId, month: month, year: year) !=
          null) {
        continue;
      }
      final copy = BudgetModel(
        id: const Uuid().v4(),
        categoryId: b.categoryId,
        limitAmount: b.limitAmount,
        month: month,
        year: year,
      );
      additions[copy.id] = copy;
    }

    if (additions.isNotEmpty) await _box.putAll(additions);
    return additions.length;
  }
}
