import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lumina/core/theme/lumina_colors.dart';
import 'package:lumina/core/theme/lumina_theme.dart';
import 'package:lumina/features/categories/data/models/custom_category_model.dart';
import 'package:lumina/features/categories/presentation/cubits/categories_cubit.dart';
import 'package:lumina/features/categories/presentation/cubits/categories_state.dart';
import 'package:lumina/features/settings/presentation/cubits/currency_cubit.dart';
import 'package:lumina/features/transactions/data/models/history_expense_model.dart';
import 'package:lumina/features/transactions/presentation/cubits/history_cubit.dart';
import 'package:lumina/features/transactions/presentation/cubits/history_state.dart';
import 'package:lumina/features/transactions/presentation/widgets/transaction_tile.dart';
import 'package:lumina/l10n/app_localizations.dart';

class RecentTransactionsList extends StatelessWidget {
  const RecentTransactionsList({super.key, this.limit = 5});

  final int limit;

  @override
  Widget build(BuildContext context) {
    final catState = context.watch<CategoriesCubit>().state;
    final symbol = context.select((CurrencyCubit c) => c.state.symbol);
    final byId = <String, CustomCategory>{
      if (catState is CategoriesLoaded)
        for (final c in catState.categories) c.id: c,
    };

    // Deliberately ignores History's type/category/search filters: the
    // dashboard always shows the latest operations of the selected month.
    return BlocBuilder<HistoryCubit, HistoryState>(
      buildWhen: (p, n) =>
          p.selectedMonth != n.selectedMonth ||
          p.selectedYear != n.selectedYear ||
          !listEquals(p.allRecords, n.allRecords),
      builder: (context, state) {
        // allRecords is already sorted newest-first by HistoryCubit.
        final items = state.allRecords
            .where(
              (r) =>
                  r.date.year == state.selectedYear &&
                  r.date.month == state.selectedMonth,
            )
            .take(limit)
            .toList();

        if (items.isEmpty) {
          return SliverToBoxAdapter(
            child: _EmptyRecent(firstRun: state.allRecords.isEmpty),
          );
        }

        return SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          sliver: SliverList.builder(
            itemCount: items.length,
            itemBuilder: (context, index) {
              final entity = items[index];
              final keyValue = entity.id.isNotEmpty
                  ? entity.id
                  : '${entity.date.millisecondsSinceEpoch}_${entity.price}_$index';

              return Padding(
                padding: EdgeInsets.only(
                  bottom: index < items.length - 1 ? 8 : 0,
                ),
                child: TransactionTile(
                  key: ValueKey(keyValue),
                  record: HistoryExpenseModel.fromEntity(entity),
                  category: byId[entity.category],
                  currencySymbol: symbol,
                ),
              );
            },
          ),
        );
      },
    );
  }
}

class _EmptyRecent extends StatelessWidget {
  const _EmptyRecent({required this.firstRun});

  final bool firstRun;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surfaceColor =
        isDark ? LuminaColors.darkSurface : LuminaColors.surface;
    final secondaryText =
        isDark ? LuminaColors.darkTextSecondary : LuminaColors.textSecondary;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: isDark ? const [] : LuminaTheme.premiumShadow,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            firstRun ? loc.noTransactionsYet : loc.noExpensesForPeriod,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: secondaryText,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          if (firstRun) ...[
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () => context.push('/add-transaction'),
              icon: const Icon(Icons.add_rounded),
              label: Text(loc.create),
            ),
          ],
        ],
      ),
    );
  }
}
