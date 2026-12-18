import 'package:lumina/features/recurring/domain/entities/recurring_expense.dart';
import 'package:lumina/features/transactions/data/models/history_expense_model.dart';

abstract interface class IRecurringRepository {
  Future<List<RecurringExpense>> getRecurring();

  Stream<List<RecurringExpense>> watchRecurring();

  String transactionId(String recurringId, int year, int month);

  Future<void> checkAndProcessRecurring(
    Future<void> Function(HistoryExpenseModel) onAddTransaction,
  );

  Future<void> addRecurring({
    required String productName,
    required double price,
    required String categoryId,
    required bool isIncome,
    required int dayOfMonth,
    String? accountId,
  });

  Future<void> update({
    required String id,
    required String productName,
    required double price,
    required String categoryId,
    required bool isIncome,
    required int dayOfMonth,
    String? accountId,
  });

  Future<void> delete(String id);

  Future<void> restore(RecurringExpense item);
}
