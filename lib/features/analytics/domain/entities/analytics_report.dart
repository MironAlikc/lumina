import 'package:equatable/equatable.dart';
import 'package:lumina/features/transactions/data/models/history_expense_model.dart';

class CategorySpend extends Equatable {
  const CategorySpend({
    required this.categoryId,
    required this.amount,
    this.previousAmount = 0,
    this.storedName,
  });

  final String categoryId;
  final double amount;

  /// Spent in this category in the previous month (0 if nothing).
  final double previousAmount;
  final String? storedName;

  @override
  List<Object?> get props => [categoryId, amount, previousAmount, storedName];
}

class DailySpend extends Equatable {
  const DailySpend({required this.day, required this.amount});

  final int day;
  final double amount;

  @override
  List<Object?> get props => [day, amount];
}

class AnalyticsReport extends Equatable {
  const AnalyticsReport({
    required this.year,
    required this.month,
    required this.totalSpent,
    required this.previousMonthTotal,
    required this.averagePerDay,
    required this.byCategory,
    required this.daily,
    required this.monthExpenses,
  });

  final int year;
  final int month;
  final double totalSpent;
  final double previousMonthTotal;

  /// Spent per elapsed day: up to today for the current month, the whole
  /// month for past months, 0 for future months.
  final double averagePerDay;
  final List<CategorySpend> byCategory;
  final List<DailySpend> daily;
  final List<HistoryExpenseModel> monthExpenses;

  @override
  List<Object?> get props => [
        year,
        month,
        totalSpent,
        previousMonthTotal,
        averagePerDay,
        byCategory,
        daily,
        monthExpenses,
      ];
}
