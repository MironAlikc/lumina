import 'package:flutter/foundation.dart';

@immutable
class GoalExpense {
  const GoalExpense({
    required this.id,
    required this.title,
    required this.targetAmount,
    required this.currentAmount,
    required this.icon,
    required this.colorValue,
  });

  final String id;
  final String title;
  final double targetAmount;
  final double currentAmount;
  final String icon;
  final int colorValue;

  bool get isCompleted => currentAmount >= targetAmount;

  double get progress =>
      targetAmount <= 0 ? 0.0 : (currentAmount / targetAmount).clamp(0.0, 1.0);

  GoalExpense copyWith({
    String? id,
    String? title,
    double? targetAmount,
    double? currentAmount,
    String? icon,
    int? colorValue,
  }) {
    return GoalExpense(
      id: id ?? this.id,
      title: title ?? this.title,
      targetAmount: targetAmount ?? this.targetAmount,
      currentAmount: currentAmount ?? this.currentAmount,
      icon: icon ?? this.icon,
      colorValue: colorValue ?? this.colorValue,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GoalExpense &&
        other.id == id &&
        other.title == title &&
        other.targetAmount == targetAmount &&
        other.currentAmount == currentAmount &&
        other.icon == icon &&
        other.colorValue == colorValue;
  }

  @override
  int get hashCode =>
      Object.hash(id, title, targetAmount, currentAmount, icon, colorValue);
}
