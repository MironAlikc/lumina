import 'package:hive/hive.dart';
import 'package:lumina/core/database/hive_client.dart';
import 'package:lumina/core/utils/money.dart';
import 'package:lumina/features/goals/data/models/goal_expense_model.dart';
import 'package:lumina/features/goals/domain/entities/goal_expense.dart';
import 'package:lumina/features/goals/domain/repositories/goal_repository.dart';
import 'package:uuid/uuid.dart';

class GoalRepositoryImpl implements IGoalRepository {
  static const String boxName = HiveClient.goalsBox;

  Box<GoalExpenseModel> get _box => Hive.box<GoalExpenseModel>(boxName);

  List<GoalExpense> _readAll() => [
        for (final model in _box.values) model.toEntity(),
      ];

  @override
  Future<List<GoalExpense>> getGoals() async => _readAll();

  @override
  Stream<List<GoalExpense>> watchGoals() async* {
    yield _readAll();
    await for (final _ in _box.watch()) {
      yield _readAll();
    }
  }

  @override
  Future<GoalExpense> addGoal({
    required String title,
    required double targetAmount,
    required String icon,
    required int colorValue,
  }) async {
    final name = title.trim();
    final target = Money.round2(targetAmount);
    if (name.isEmpty || target <= 0) {
      throw ArgumentError('A goal needs a name and a positive target');
    }

    final model = GoalExpenseModel(
      id: const Uuid().v4(),
      title: name,
      targetAmount: target,
      currentAmount: 0,
      icon: icon,
      colorValue: colorValue,
    );
    await _box.put(model.id, model);
    return model.toEntity();
  }

  @override
  Future<double> depositToGoal(
    GoalExpense goal,
    double amount, {
    required Future<void> Function(double applied) recordExpense,
  }) async {
    final current = _box.get(goal.id);
    if (current == null) return 0;

    final value = Money.round2(amount);
    final remaining =
        Money.round2(current.targetAmount - current.currentAmount);
    if (value <= 0 || remaining <= 0) return 0;

    final applied = value > remaining ? remaining : value;
    final updated = current.copyWith(
      currentAmount: Money.round2(current.currentAmount + applied),
    );

    await _box.put(current.id, updated);

    try {
      await recordExpense(applied);
    } catch (_) {
      await _box.put(current.id, current);
      rethrow;
    }
    return applied;
  }

  @override
  Future<void> deleteGoal(String id) => _box.delete(id);
}
