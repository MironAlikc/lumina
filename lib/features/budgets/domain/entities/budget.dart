import 'package:flutter/foundation.dart';

@immutable
class Budget {
  const Budget({
    required this.id,
    required this.categoryId,
    required this.limitAmount,
    required this.month,
    required this.year,
  });

  final String id;
  final String categoryId;
  final double limitAmount;
  final int month;
  final int year;

  Budget copyWith({
    String? id,
    String? categoryId,
    double? limitAmount,
    int? month,
    int? year,
  }) {
    return Budget(
      id: id ?? this.id,
      categoryId: categoryId ?? this.categoryId,
      limitAmount: limitAmount ?? this.limitAmount,
      month: month ?? this.month,
      year: year ?? this.year,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Budget &&
        other.id == id &&
        other.categoryId == categoryId &&
        other.limitAmount == limitAmount &&
        other.month == month &&
        other.year == year;
  }

  @override
  int get hashCode => Object.hash(id, categoryId, limitAmount, month, year);
}
