import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lumina/core/di/injection_container.dart';
import 'package:lumina/core/services/supabase_sync_service.dart';
import 'package:lumina/core/theme/lumina_colors.dart';
import 'package:lumina/core/widgets/lumina_loading_widget.dart';
import 'package:lumina/core/widgets/responsive_layout.dart';
import 'package:lumina/features/accounts/presentation/cubits/account_cubit.dart';
import 'package:lumina/features/accounts/presentation/cubits/account_state.dart';
import 'package:lumina/features/bank_sync/data/monobank_sync_service.dart';
import 'package:lumina/features/budgets/presentation/widgets/budget_limit_sheet.dart';
import 'package:lumina/features/dashboard/data/repositories/dashboard_repository_impl.dart';
import 'package:lumina/features/dashboard/domain/usecases/calculate_spending_pace_usecase.dart';
import 'package:lumina/features/dashboard/presentation/widgets/dashboard_balance_card.dart';
import 'package:lumina/features/dashboard/presentation/widgets/dashboard_extras.dart';
import 'package:lumina/features/dashboard/presentation/widgets/dashboard_header_widget.dart';
import 'package:lumina/features/dashboard/presentation/widgets/recent_transactions_list.dart';
import 'package:lumina/features/pro/presentation/pro_cubit.dart';
import 'package:lumina/features/transactions/domain/entities/history_expense.dart';
import 'package:lumina/features/transactions/presentation/cubits/history_cubit.dart';
import 'package:lumina/features/transactions/presentation/cubits/history_state.dart';
import 'package:lumina/l10n/app_localizations.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  static final DashboardRepositoryImpl _dashboardRepo =
      DashboardRepositoryImpl();
  static const _calculatePace = CalculateSpendingPaceUseCase();

  /// Opens the History tab in a predictable state: "see all" shows
  /// everything, income/expense taps show only that type. A leftover
  /// category filter is cleared so the list is never unexpectedly empty.
  void _openHistory(
    BuildContext context, {
    HistoryFilterType type = HistoryFilterType.all,
  }) {
    context.read<HistoryCubit>()
      ..changeCategoryFilter(null)
      ..changeFilter(type);
    context.go('/history');
  }

  static double _spentOn(List<HistoryExpense> records, DateTime day) {
    var sum = 0.0;
    for (final r in records) {
      if (r.isExpense &&
          r.date.year == day.year &&
          r.date.month == day.month &&
          r.date.day == day.day) {
        sum += r.price;
      }
    }
    return sum;
  }

  Future<void> _refresh(BuildContext context) async {
    HapticFeedback.mediumImpact();
    final history = context.read<HistoryCubit>();
    final accounts = context.read<AccountCubit>();
    final mono = sl<MonobankSyncService>();
    final isPro = context.read<ProCubit>().state;
    if (isPro &&
        await mono.isConnected() &&
        mono.cooldownLeft() == Duration.zero) {
      try {
        await mono.sync(accounts: accounts, history: history);
      } catch (e) {
        // Pull-to-refresh must never fail because of the bank; the
        // Monobank screen shows the exact error.
        debugPrint('Monobank sync on refresh skipped: $e');
      }
    }
    await history.loadRecords();
    try {
      await SupabaseSyncService.instance.syncNow();
    } catch (e) {
      debugPrint('Account sync error on pull-to-refresh: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor =
        isDark ? LuminaColors.darkBackground : LuminaColors.background;
    final surfaceColor =
        isDark ? LuminaColors.darkSurface : LuminaColors.surface;
    final mainText = isDark ? LuminaColors.darkTextMain : LuminaColors.textMain;

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        bottom: false,
        child: ResponsiveLayout(
          child: BlocSelector<HistoryCubit, HistoryState, bool>(
            selector: (s) => s.isLoading && s.allRecords.isEmpty,
            builder: (context, showSkeleton) {
              if (showSkeleton) return const LuminaLoadingWidget();

              return RefreshIndicator(
                color: LuminaColors.accent,
                backgroundColor: surfaceColor,
                strokeWidth: 2.5,
                onRefresh: () => _refresh(context),
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics(),
                  ),
                  slivers: [
                    const SliverToBoxAdapter(child: DashboardHeaderWidget()),
                    SliverToBoxAdapter(
                      child: BlocBuilder<AccountCubit, AccountState>(
                        buildWhen: (p, n) =>
                            p.totalBalance != n.totalBalance ||
                            p.accounts.isEmpty != n.accounts.isEmpty,
                        builder: (context, accountState) =>
                            BlocBuilder<HistoryCubit, HistoryState>(
                          buildWhen: (p, n) =>
                              p.totalBalance != n.totalBalance ||
                              p.totalIncomes != n.totalIncomes ||
                              p.totalExpenses != n.totalExpenses ||
                              p.budgetLimit != n.budgetLimit ||
                              p.selectedMonth != n.selectedMonth ||
                              p.selectedYear != n.selectedYear ||
                              !identical(p.allRecords, n.allRecords),
                          builder: (context, s) {
                            final summary = _dashboardRepo.fromHistoryState(s);
                            final now = DateTime.now();
                            final pace = _calculatePace(
                              limit: summary.budgetLimit,
                              spent: summary.expenses,
                              spentToday: _spentOn(s.allRecords, now),
                              year: s.selectedYear,
                              month: s.selectedMonth,
                              now: now,
                            );
                            return DashboardBalanceCard(
                              accountsTotal: accountState.accounts.isEmpty
                                  ? null
                                  : accountState.totalBalance,
                              monthNet: summary.balance,
                              income: summary.income,
                              expenses: summary.expenses,
                              pace: pace,
                              onAccountsTap: () =>
                                  context.pushNamed('accounts'),
                              onIncomeTap: () => _openHistory(
                                context,
                                type: HistoryFilterType.income,
                              ),
                              onExpenseTap: () => _openHistory(
                                context,
                                type: HistoryFilterType.expense,
                              ),
                              onLimitTap: () =>
                                  BudgetLimitSheet.show(context, s.budgetLimit),
                            );
                          },
                        ),
                      ),
                    ),
                    const SliverToBoxAdapter(child: DashboardExtras()),
                    const SliverToBoxAdapter(child: SizedBox(height: 20)),
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 0, 12, 4),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              loc.recentTransactions,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: mainText,
                              ),
                            ),
                            TextButton(
                              onPressed: () => _openHistory(context),
                              child: Text(
                                loc.seeAll,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const RecentTransactionsList(limit: 5),
                    SliverToBoxAdapter(
                      child: SizedBox(
                        height: MediaQuery.paddingOf(context).bottom + 110,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
