import 'package:lumina/features/bank_sync/domain/mcc_category_mapper.dart';
import 'package:lumina/features/bank_sync/domain/mono_models.dart';
import 'package:lumina/features/transactions/domain/entities/history_expense.dart';

/// Turns a Monobank statement into Lumina records.
class MonoStatementMapper {
  const MonoStatementMapper();

  static const idPrefix = 'mono_';

  static String recordId(MonoStatementItem item) => '$idPrefix${item.id}';

  /// [existingIds]: ids already stored. Those are skipped so a re-sync never
  /// duplicates records or overwrites a category the user corrected.
  List<HistoryExpense> call({
    required List<MonoStatementItem> items,
    required String luminaAccountId,
    required Set<String> existingIds,
  }) {
    final result = <HistoryExpense>[];
    for (final item in items) {
      if (item.amount == 0) continue;
      if (MccCategoryMapper.isCashWithdrawal(item.mcc)) continue;
      final id = recordId(item);
      if (existingIds.contains(id)) continue;

      final isExpense = item.amount < 0;
      final description = item.description.trim();
      result.add(
        HistoryExpense(
          id: id,
          date: DateTime.fromMillisecondsSinceEpoch(
            item.time * 1000,
            isUtc: true,
          ).toLocal(),
          productName: description.isNotEmpty ? description : 'Monobank',
          price: item.amount.abs() / 100,
          isSynced: false,
          category:
              isExpense ? MccCategoryMapper.categoryFor(item.mcc) : '',
          type: isExpense ? 'expense' : 'income',
          accountId: luminaAccountId,
        ),
      );
    }
    return result;
  }
}
