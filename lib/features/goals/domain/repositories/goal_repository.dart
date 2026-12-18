import 'package:lumina/features/goals/domain/entities/goal_expense.dart';

abstract interface class IGoalRepository {
  static const String goalsCategoryId = 'cat_goals';

  Future<List<GoalExpense>> getGoals();

  Stream<List<GoalExpense>> watchGoals();

  Future<GoalExpense> addGoal({
    required String title,
    required double targetAmount,
    required String icon,
    required int colorValue,
  });

  Future<double> depositToGoal(
    GoalExpense goal,
    double amount, {
    required Future<void> Function(double applied) recordExpense,
  });

  Future<void> deleteGoal(String id);
}
