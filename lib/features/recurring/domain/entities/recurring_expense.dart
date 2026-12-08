import 'package:flutter/foundation.dart';

@immutable
class RecurringExpense {
  const RecurringExpense({
    required this.id,
    required this.productName,
    required this.price,
    required this.categoryId,
    required this.isIncome,
    required this.dayOfMonth,
    required this.typeName,
    required this.lastProcessedMonth,
    required this.lastProcessedYear,
    this.accountId,
  });

  final String id;
  final String productName;
  final double price;
  final String categoryId;
  final bool isIncome;
  final int dayOfMonth;
  final String typeName;
  final int lastProcessedMonth;
  final int lastProcessedYear;
  final String? accountId;

  RecurringExpense copyWith({
    String? id,
    String? productName,
    double? price,
    String? categoryId,
    bool? isIncome,
    int? dayOfMonth,
    String? typeName,
    int? lastProcessedMonth,
    int? lastProcessedYear,
    String? accountId,
  }) {
    return RecurringExpense(
      id: id ?? this.id,
      productName: productName ?? this.productName,
      price: price ?? this.price,
      categoryId: categoryId ?? this.categoryId,
      isIncome: isIncome ?? this.isIncome,
      dayOfMonth: dayOfMonth ?? this.dayOfMonth,
      typeName: typeName ?? this.typeName,
      lastProcessedMonth: lastProcessedMonth ?? this.lastProcessedMonth,
      lastProcessedYear: lastProcessedYear ?? this.lastProcessedYear,
      accountId: accountId ?? this.accountId,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is RecurringExpense &&
        other.id == id &&
        other.productName == productName &&
        other.price == price &&
        other.categoryId == categoryId &&
        other.isIncome == isIncome &&
        other.dayOfMonth == dayOfMonth &&
        other.typeName == typeName &&
        other.lastProcessedMonth == lastProcessedMonth &&
        other.lastProcessedYear == lastProcessedYear &&
        other.accountId == accountId;
  }

  @override
  int get hashCode => Object.hash(
        id,
        productName,
        price,
        categoryId,
        isIncome,
        dayOfMonth,
        typeName,
        lastProcessedMonth,
        lastProcessedYear,
        accountId,
      );
}
