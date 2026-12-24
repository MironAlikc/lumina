import 'package:lumina/features/transactions/domain/entities/history_expense.dart';

abstract interface class IHistoryRepository {
  List<HistoryExpense> getAllExpenses();

  HistoryExpense? getById(String id);

  Future<void> saveExpense(HistoryExpense expense);

  Future<void> deleteExpense(String id);

  /// Records a bank sync must leave alone: operations the user deleted, and
  /// both sides of a purchase recorded by hand and by the bank.
  Set<String> getHandledImportIds();

  Future<void> markImportHandled(Iterable<String> ids);

  double getBudgetLimit();

  Future<void> saveBudgetLimit(double limit);
}
