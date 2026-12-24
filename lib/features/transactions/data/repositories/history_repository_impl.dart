import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';
import 'package:lumina/core/database/hive_client.dart';
import 'package:lumina/features/bank_sync/domain/mono_statement_mapper.dart';
import 'package:lumina/features/transactions/data/models/history_expense_model.dart';
import 'package:lumina/features/transactions/domain/entities/history_expense.dart';
import 'package:lumina/features/transactions/domain/repositories/history_repository.dart';

class HistoryRepositoryImpl implements IHistoryRepository {
  static const String _budgetLimitKey = 'budget_limit';
  static const String _handledImportsKey = 'handled_import_ids';

  Box<HistoryExpenseModel> get _box =>
      Hive.box<HistoryExpenseModel>(HiveClient.historyBox);

  Box<dynamic> get _settingsBox => Hive.box(HiveClient.settingsBox);

  @override
  List<HistoryExpense> getAllExpenses() {
    final models = _box.values.toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    return [for (final model in models) model.toEntity()];
  }

  @override
  HistoryExpense? getById(String id) => _box.get(id)?.toEntity();

  @override
  Future<void> saveExpense(HistoryExpense expense) async {
    await _box.put(expense.id, HistoryExpenseModel.fromEntity(expense));
  }

  @override
  Future<void> deleteExpense(String id) async {
    await _box.delete(id);
    if (MonoStatementMapper.isImported(id)) await markImportHandled([id]);
  }

  @override
  Set<String> getHandledImportIds() => {
        ...?(_settingsBox.get(_handledImportsKey) as List?)?.cast<String>(),
      };

  @override
  Future<void> markImportHandled(Iterable<String> ids) async {
    if (ids.isEmpty) return;
    await _settingsBox.put(
      _handledImportsKey,
      {...getHandledImportIds(), ...ids}.toList(),
    );
  }

  @override
  double getBudgetLimit() {
    try {
      final raw = _settingsBox.get(_budgetLimitKey, defaultValue: 0.0);
      return raw is num ? raw.toDouble() : 0.0;
    } catch (e, st) {
      debugPrint('budget_limit read failed: $e\n$st');
      return 0.0;
    }
  }

  @override
  Future<void> saveBudgetLimit(double limit) async {
    try {
      await _settingsBox.put(_budgetLimitKey, limit);
    } catch (e, st) {
      debugPrint('budget_limit write failed: $e\n$st');
    }
  }
}
