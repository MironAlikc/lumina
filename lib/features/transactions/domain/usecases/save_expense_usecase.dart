import 'package:lumina/features/transactions/domain/entities/history_expense.dart';
import 'package:lumina/features/transactions/domain/repositories/history_repository.dart';

class SaveExpenseUseCase {
  const SaveExpenseUseCase(this._repository);

  final IHistoryRepository _repository;

  Future<void> call(HistoryExpense expense) => _repository.saveExpense(expense);
}
