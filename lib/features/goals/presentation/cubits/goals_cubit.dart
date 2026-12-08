import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lumina/features/goals/domain/entities/goal_expense.dart';
import 'package:lumina/features/goals/domain/repositories/goal_repository.dart';
import 'package:lumina/features/goals/presentation/cubits/goals_state.dart';

class GoalsCubit extends Cubit<GoalsState> {
  GoalsCubit(this._repository) : super(const GoalsState(isLoading: true)) {
    _subscribe();
  }

  final IGoalRepository _repository;
  StreamSubscription<List<GoalExpense>>? _subscription;

  void _subscribe() {
    _subscription?.cancel();
    _subscription = _repository.watchGoals().listen(
      (goals) {
        if (!isClosed) {
          emit(state.copyWith(
              goals: goals, isLoading: false, errorMessage: null));
        }
      },
      onError: (Object error, StackTrace stackTrace) {
        debugPrint('watchGoals failed: $error\n$stackTrace');
        if (!isClosed) {
          emit(
            state.copyWith(
              isLoading: false,
              errorMessage: error.toString(),
            ),
          );
        }
      },
    );
  }

  Future<void> addGoal({
    required String title,
    required double targetAmount,
    required String icon,
    required int colorValue,
  }) async {
    await _repository.addGoal(
      title: title,
      targetAmount: targetAmount,
      icon: icon,
      colorValue: colorValue,
    );
  }

  Future<double> depositToGoal(
    GoalExpense goal,
    double amount, {
    required Future<void> Function(double applied) recordExpense,
  }) {
    return _repository.depositToGoal(
      goal,
      amount,
      recordExpense: recordExpense,
    );
  }

  Future<void> deleteGoal(String id) => _repository.deleteGoal(id);

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
