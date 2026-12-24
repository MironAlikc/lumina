import 'package:lumina/features/bank_sync/domain/mcc_category_mapper.dart';
import 'package:lumina/features/bank_sync/domain/mono_models.dart';
import 'package:lumina/features/transactions/domain/entities/history_expense.dart';

/// Turns a Monobank statement into Lumina records.
class MonoStatementMapper {
  const MonoStatementMapper();

  static const idPrefix = 'mono_';

  static String recordId(MonoStatementItem item) => '$idPrefix${item.id}';

  static bool isImported(String recordId) => recordId.startsWith(idPrefix);

  /// "  Сільпо  " / "СІЛЬПО" → "сільпо": one key per merchant.
  static String merchantKey(String name) =>
      name.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');

  /// Merchant → category the user last used for it. If someone moves
  /// "Сільпо" from Shopping to Food once, later purchases there follow.
  /// The newest expense per merchant wins.
  static Map<String, String> learnCategories(Iterable<HistoryExpense> records) {
    final sorted = records
        .where((r) => r.isExpense && r.category.isNotEmpty)
        .toList()
      ..sort((a, b) => a.date.compareTo(b.date));
    return {
      for (final r in sorted)
        if (merchantKey(r.productName).isNotEmpty)
          merchantKey(r.productName): r.category,
    };
  }

  /// [existingIds]: ids already stored or dismissed. Those are skipped so a
  /// re-sync never duplicates records or overwrites a corrected category.
  List<HistoryExpense> call({
    required List<MonoStatementItem> items,
    required String luminaAccountId,
    required Set<String> existingIds,
    Map<String, String> learnedCategories = const {},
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
          category: isExpense
              ? learnedCategories[merchantKey(description)] ??
                  MccCategoryMapper.categoryFor(item.mcc)
              : '',
          type: isExpense ? 'expense' : 'income',
          accountId: luminaAccountId,
        ),
      );
    }
    return result;
  }
}
