import 'package:flutter/foundation.dart';
import 'package:lumina/features/budgets/domain/entities/budget.dart';

@immutable
class BudgetsState {
  const BudgetsState({
    required this.period,
    this.budgets = const [],
    this.hiddenIds = const {},
    this.isLoading = false,
    this.errorMessage,
  });

  final DateTime period;
  final List<Budget> budgets;
  final Set<String> hiddenIds;
  final bool isLoading;
  final String? errorMessage;

  List<Budget> get visibleBudgets => [
        for (final b in budgets)
          if (!hiddenIds.contains(b.id)) b,
      ];

  Set<String> get takenCategoryIds => {for (final b in budgets) b.categoryId};

  BudgetsState copyWith({
    DateTime? period,
    List<Budget>? budgets,
    Set<String>? hiddenIds,
    bool? isLoading,
    String? errorMessage,
  }) {
    return BudgetsState(
      period: period ?? this.period,
      budgets: budgets ?? this.budgets,
      hiddenIds: hiddenIds ?? this.hiddenIds,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is BudgetsState &&
        other.period == period &&
        listEquals(other.budgets, budgets) &&
        setEquals(other.hiddenIds, hiddenIds) &&
        other.isLoading == isLoading &&
        other.errorMessage == errorMessage;
  }

  @override
  int get hashCode => Object.hash(
        period,
        Object.hashAll(budgets),
        Object.hashAll(hiddenIds),
        isLoading,
        errorMessage,
      );
}
