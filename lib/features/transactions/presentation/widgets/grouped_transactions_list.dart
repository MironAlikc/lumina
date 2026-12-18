import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:lumina/core/theme/lumina_colors.dart';
import 'package:lumina/core/theme/lumina_theme.dart';
import 'package:lumina/core/utils/money.dart';
import 'package:lumina/features/categories/data/models/custom_category_model.dart';
import 'package:lumina/features/transactions/data/models/history_expense_model.dart';
import 'package:lumina/features/transactions/presentation/widgets/transaction_tile.dart';
import 'package:lumina/l10n/app_localizations.dart';

class GroupedTransactionsList extends StatelessWidget {
  const GroupedTransactionsList({
    super.key,
    required this.records,
    required this.categories,
    required this.currencySymbol,
  });

  final List<HistoryExpenseModel> records;
  final List<CustomCategory> categories;
  final String currencySymbol;

  CustomCategory? _findCategory(HistoryExpenseModel record) {
    if (record.categoryId.isNotEmpty) {
      for (final cat in categories) {
        if (record.categoryId == cat.id) return cat;
      }
    }
    final name =
        (record.categoryName ?? record.productName).trim().toLowerCase();
    if (name.isEmpty) return null;
    for (final cat in categories) {
      if (_matchesCategory(cat, name)) return cat;
    }
    return null;
  }

  bool _matchesCategory(CustomCategory cat, String needle) {
    if (cat.name.toLowerCase() == needle) return true;
    return switch (cat.id) {
      'cat_food' => needle == 'food' || needle == 'food & drinks',
      'cat_transport' => needle == 'transport',
      'cat_shopping' => needle == 'shopping',
      'cat_entertainment' => needle == 'entertainment',
      'cat_housing' => needle == 'housing' || needle == 'home',
      'cat_salary' || 'cat_income' => needle == 'salary' || needle == 'income',
      _ => false,
    };
  }

  String _headerFor(DateTime date, BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toString();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(date.year, date.month, date.day);

    if (target == today) return loc.today.toUpperCase();
    if (target == today.subtract(const Duration(days: 1))) {
      return loc.yesterday.toUpperCase();
    }

    final pattern = date.year != now.year ? 'd MMMM y' : 'd MMMM';
    return DateFormat(pattern, locale).format(target);
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surfaceColor =
        isDark ? LuminaColors.darkSurface : LuminaColors.surface;
    final secondaryText =
        isDark ? LuminaColors.darkTextSecondary : LuminaColors.textSecondary;

    if (records.isEmpty) {
      return SliverToBoxAdapter(
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
          decoration: BoxDecoration(
            color: surfaceColor,
            borderRadius: BorderRadius.circular(20),
            boxShadow: isDark ? const [] : LuminaTheme.premiumShadow,
          ),
          child: Center(
            child: Text(
              loc.noExpensesForMonth,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: secondaryText,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
      );
    }

    final grouped = <DateTime, List<HistoryExpenseModel>>{};
    final sorted = [...records]..sort((a, b) => b.date.compareTo(a.date));
    for (final record in sorted) {
      final key = DateTime(
        record.date.year,
        record.date.month,
        record.date.day,
      );
      grouped.putIfAbsent(key, () => []).add(record);
    }
    final days = grouped.keys.toList()..sort((a, b) => b.compareTo(a));

    return SliverList(
      delegate: SliverChildBuilderDelegate((context, index) {
        final day = days[index];
        final dayTransactions = grouped[day]!;

        // Net of the day; transfers move money between own accounts and
        // do not change it.
        var dayNet = 0.0;
        for (final tx in dayTransactions) {
          if (tx.type == TransactionType.income) {
            dayNet += tx.price;
          } else if (tx.type == TransactionType.expense) {
            dayNet -= tx.price;
          }
        }
        dayNet = Money.round2(dayNet);
        final locale = Localizations.localeOf(context).toString();
        final dayNetText = dayNet == 0
            ? ''
            : '${dayNet > 0 ? '+' : '−'}'
                '${Money.format(dayNet.abs(), locale, symbol: currencySymbol)}';

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      _headerFor(day, context),
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: secondaryText,
                        letterSpacing: 0.4,
                      ),
                    ),
                  ),
                  if (dayNetText.isNotEmpty)
                    Text(
                      dayNetText,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color:
                            dayNet > 0 ? LuminaColors.success : secondaryText,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                ],
              ),
            ),
            ...dayTransactions.map(
              (tx) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                child: TransactionTile(
                  record: tx,
                  category: _findCategory(tx),
                  currencySymbol: currencySymbol,
                ),
              ),
            ),
          ],
        );
      }, childCount: days.length),
    );
  }
}
