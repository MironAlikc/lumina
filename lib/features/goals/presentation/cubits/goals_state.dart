import 'package:flutter/foundation.dart';
import 'package:lumina/features/goals/domain/entities/goal_expense.dart';

@immutable
class GoalsState {
  const GoalsState({
    this.goals = const [],
    this.isLoading = false,
    this.errorMessage,
  });

  final List<GoalExpense> goals;
  final bool isLoading;
  final String? errorMessage;

  GoalsState copyWith({
    List<GoalExpense>? goals,
    bool? isLoading,
    String? errorMessage,
  }) {
    return GoalsState(
      goals: goals ?? this.goals,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GoalsState &&
        listEquals(other.goals, goals) &&
        other.isLoading == isLoading &&
        other.errorMessage == errorMessage;
  }

  @override
  int get hashCode => Object.hash(
        Object.hashAll(goals),
        isLoading,
        errorMessage,
      );
}
