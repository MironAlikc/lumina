import 'package:lumina/features/transactions/domain/entities/history_expense.dart';

abstract interface class IHistoryRepository {
  List<HistoryExpense> getAllExpenses();

  HistoryExpense? getById(String id);

  Future<void> saveExpense(HistoryExpense expense);

  Future<void> syncWithCloud(HistoryExpense expense);

  Future<void> deleteExpense(String id);

  Future<void> deleteFromCloud(String id);

  Future<void> syncUnsyncedRecords();

  double getBudgetLimit();

  Future<void> saveBudgetLimit(double limit);
}
