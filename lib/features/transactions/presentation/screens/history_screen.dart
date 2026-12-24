import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lumina/core/theme/lumina_colors.dart';
import 'package:lumina/core/theme/lumina_dimensions.dart';
import 'package:lumina/core/widgets/responsive_layout.dart';
import 'package:lumina/features/categories/data/models/custom_category_model.dart';
import 'package:lumina/features/categories/presentation/cubits/categories_cubit.dart';
import 'package:lumina/features/categories/presentation/cubits/categories_state.dart';
import 'package:lumina/features/settings/presentation/cubits/currency_cubit.dart';
import 'package:lumina/features/transactions/data/models/history_expense_model.dart';
import 'package:lumina/features/transactions/presentation/cubits/history_cubit.dart';
import 'package:lumina/features/transactions/presentation/cubits/history_state.dart';
import 'package:lumina/features/transactions/presentation/widgets/calendar/monthly_calendar_widget.dart';
import 'package:lumina/features/transactions/presentation/widgets/grouped_transactions_list.dart';
import 'package:lumina/features/transactions/presentation/widgets/history_filter_row.dart';
import 'package:lumina/features/transactions/presentation/widgets/history_view_switcher.dart';
import 'package:lumina/features/transactions/presentation/widgets/matrix/monthly_matrix_widget.dart';
import 'package:lumina/features/transactions/presentation/widgets/month_chips_bar.dart';
import 'package:lumina/l10n/app_localizations.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _editRecord(BuildContext context, HistoryExpenseModel transaction) {
    context.pushNamed(
      'add-transaction',
      extra: {
        'name': transaction.productName,
        'price': transaction.price,
        'id': transaction.id,
        'categoryId': transaction.categoryId,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final currencySymbol = context.watch<CurrencyCubit>().state.symbol;
    // History lives in a shell tab: leave room for the floating nav bar.
    final bottomGap = LuminaDimensions.navBarSpace(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final bgColor =
        isDark ? LuminaColors.darkBackground : LuminaColors.background;
    final surfaceColor =
        isDark ? LuminaColors.darkSurface : LuminaColors.surface;
    final mainText = isDark ? LuminaColors.darkTextMain : LuminaColors.textMain;
    final secondaryText =
        isDark ? LuminaColors.darkTextSecondary : LuminaColors.textSecondary;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text(
          loc.history,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: mainText,
            fontSize: 18,
          ),
        ),
      ),
      body: ResponsiveLayout(
        child: BlocBuilder<HistoryCubit, HistoryState>(
          builder: (context, historyState) {
            return BlocBuilder<CategoriesCubit, CategoriesState>(
              builder: (context, categoryState) {
                final categories = categoryState is CategoriesLoaded
                    ? categoryState.categories
                    : const <CustomCategory>[];
                final cubit = context.read<HistoryCubit>();
                final viewMode = historyState.viewMode;
                final monthHasRecords = historyState.searchQuery.isNotEmpty ||
                    historyState.allRecords.any(
                      (r) =>
                          r.date.month == historyState.selectedMonth &&
                          r.date.year == historyState.selectedYear,
                    );

                final Widget content;
                if (viewMode == HistoryViewMode.table) {
                  // The table scrolls on its own, so its header and
                  // "Total" row can stay pinned.
                  content = Padding(
                    padding: EdgeInsets.only(bottom: bottomGap - 16),
                    child: MonthlyMatrixWidget(
                      monthRecords: historyState.allRecords
                          .map(HistoryExpenseModel.fromEntity)
                          .toList(),
                      categories: categories,
                      month: historyState.selectedMonth,
                      year: historyState.selectedYear,
                      currencySymbol: currencySymbol,
                      onDeleteTransaction: (transaction) =>
                          cubit.removeRecord(transaction.id),
                      onEditTransaction: (transaction) =>
                          _editRecord(context, transaction),
                    ),
                  );
                } else {
                  content = CustomScrollView(
                    physics: const BouncingScrollPhysics(),
                    slivers: [
                      if (viewMode == HistoryViewMode.list) ...[
                        // Nothing to search or filter in an empty month.
                        if (monthHasRecords) ...[
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 4,
                              ),
                              child: ValueListenableBuilder<TextEditingValue>(
                                valueListenable: _searchController,
                                builder: (context, value, _) {
                                  return TextField(
                                    controller: _searchController,
                                    onChanged: cubit.changeSearchQuery,
                                    style: TextStyle(color: mainText),
                                    decoration: InputDecoration(
                                      hintText: loc.search,
                                      hintStyle:
                                          TextStyle(color: secondaryText),
                                      prefixIcon: Icon(
                                        Icons.search_rounded,
                                        color: secondaryText,
                                      ),
                                      suffixIcon: value.text.isNotEmpty
                                          ? IconButton(
                                              icon: Icon(
                                                Icons.clear_rounded,
                                                size: 18,
                                                color: secondaryText,
                                              ),
                                              onPressed: () {
                                                _searchController.clear();
                                                cubit.changeSearchQuery('');
                                              },
                                            )
                                          : null,
                                      filled: true,
                                      fillColor: surfaceColor,
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                        vertical: 12,
                                      ),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(16),
                                        borderSide: BorderSide.none,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                          const SliverToBoxAdapter(child: SizedBox(height: 8)),
                          const SliverToBoxAdapter(child: HistoryFilterRow()),
                          const SliverToBoxAdapter(child: SizedBox(height: 8)),
                        ],
                        GroupedTransactionsList(
                          records: historyState.filteredRecords
                              .map(HistoryExpenseModel.fromEntity)
                              .toList(),
                          categories: categories,
                          currencySymbol: currencySymbol,
                        ),
                      ] else ...[
                        SliverToBoxAdapter(
                          child: MonthlyCalendarWidget(
                            monthRecords: historyState.allRecords
                                .map(HistoryExpenseModel.fromEntity)
                                .where(
                                  (r) =>
                                      r.date.month ==
                                          historyState.selectedMonth &&
                                      r.date.year == historyState.selectedYear,
                                )
                                .toList(),
                            categories: categories,
                            month: historyState.selectedMonth,
                            year: historyState.selectedYear,
                            currencySymbol: currencySymbol,
                            onDeleteTransaction: (transaction) =>
                                cubit.removeRecord(transaction.id),
                            onEditTransaction: (transaction) =>
                                _editRecord(context, transaction),
                          ),
                        ),
                      ],
                      SliverToBoxAdapter(child: SizedBox(height: bottomGap)),
                    ],
                  );
                }

                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 10),
                      child: HistoryViewSwitcher(
                        mode: viewMode,
                        onChanged: cubit.toggleViewMode,
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20),
                      child: MonthChipsBar(),
                    ),
                    const SizedBox(height: 12),
                    Expanded(child: content),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }
}
