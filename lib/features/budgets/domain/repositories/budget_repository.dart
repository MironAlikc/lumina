import 'package:lumina/features/budgets/domain/entities/budget.dart';

abstract interface class IBudgetRepository {
  Future<List<Budget>> getBudgetsForMonth({
    required int month,
    required int year,
  });

  Stream<List<Budget>> watchBudgetsForMonth({
    required int month,
    required int year,
  });

  Future<void> setBudget({
    required String categoryId,
    required double limitAmount,
    required int month,
    required int year,
  });

  Future<void> deleteBudget(String id);

  Future<void> restoreBudget(Budget budget);

  Future<int> copyFromPreviousMonth({
    required int month,
    required int year,
  });
}
