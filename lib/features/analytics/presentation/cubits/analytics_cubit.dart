import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lumina/features/analytics/data/models/analytics_daily_point.dart';
import 'package:lumina/features/analytics/domain/usecases/calculate_month_analytics.dart';
import 'package:lumina/features/analytics/presentation/cubits/analytics_state.dart';
import 'package:lumina/features/analytics/presentation/mappers/category_display_mapper.dart';
import 'package:lumina/features/categories/data/models/custom_category_model.dart';
import 'package:lumina/features/transactions/data/models/history_expense_model.dart';
import 'package:lumina/l10n/app_localizations.dart';

class AnalyticsCubit extends Cubit<AnalyticsState> {
  AnalyticsCubit({
    required CalculateMonthAnalytics calculateMonthAnalytics,
    CategoryDisplayMapper categoryDisplayMapper = const CategoryDisplayMapper(),
  })  : _calculate = calculateMonthAnalytics,
        _mapper = categoryDisplayMapper,
        super(AnalyticsState.initial());

  final CalculateMonthAnalytics _calculate;
  final CategoryDisplayMapper _mapper;

  void toggleChartMode(bool isLine) {
    if (state.isLineChartMode == isLine) return;
    emit(state.copyWith(isLineChartMode: isLine));
  }

  void calculateAnalytics(
    List<HistoryExpenseModel> records,
    List<CustomCategory> categories,
    AppLocalizations loc,
  ) {
    _run(records, categories, loc, state.selectedDate);
  }

  void changeDate(
    DateTime date,
    List<HistoryExpenseModel> records,
    List<CustomCategory> categories,
    AppLocalizations loc,
  ) {
    _run(records, categories, loc, DateTime(date.year, date.month));
  }

  void _run(
    List<HistoryExpenseModel> records,
    List<CustomCategory> categories,
    AppLocalizations loc,
    DateTime selected,
  ) {
    if (isClosed) return;
    try {
      final report = _calculate(records: records, selected: selected);

      final slices = [
        for (final item in report.byCategory)
          () {
            final display = _mapper.resolve(
              categoryId: item.categoryId,
              storedName: item.storedName,
              categories: categories,
              loc: loc,
            );
            return AnalyticsSlice(
              categoryId: item.categoryId,
              name: display.name,
              amount: item.amount,
              colorHex: display.colorHex,
              previousAmount: item.previousAmount,
            );
          }(),
      ];
      _ensureDistinctColors(slices);

      final insight = slices.isEmpty
          ? ''
          : _insight(slices, report.totalSpent, loc) ??
              loc.insightTopSpend(
                slices.first.name,
                slices.first.percentOf(report.totalSpent).toStringAsFixed(0),
              );

      emit(
        state.copyWith(
          selectedDate: DateTime(report.year, report.month),
          isLoading: false,
          clearError: true,
          insightMessage: insight,
          totalSpent: report.totalSpent,
          previousMonthTotal: report.previousMonthTotal,
          averagePerDay: report.averagePerDay,
          slices: slices,
          dailyPoints: [
            for (final d in report.daily)
              AnalyticsDailyPoint(day: d.day, amount: d.amount),
          ],
          monthExpenses: report.monthExpenses,
        ),
      );
    } catch (e, st) {
      debugPrint('Analytics calculation failed: $e\n$st');
      emit(state.copyWith(isLoading: false, errorMessage: e.toString()));
    }
  }

  /// Changes smaller than this are noise, not news.
  static const _minChangePercent = 15.0;

  /// The most useful thing to say about the month: the biggest noticeable
  /// increase, otherwise the biggest saving; null falls back to "top spend".
  /// A change only counts if it moves at least 5% of the month's spending.
  static String? _insight(
    List<AnalyticsSlice> slices,
    double total,
    AppLocalizations loc,
  ) {
    final minMove = total * 0.05;
    AnalyticsSlice? grew;
    AnalyticsSlice? dropped;
    for (final s in slices) {
      final change = s.changePercent;
      if (change == null) continue;
      final delta = s.amount - s.previousAmount;
      if (change >= _minChangePercent && delta >= minMove) {
        if (grew == null || delta > grew.amount - grew.previousAmount) {
          grew = s;
        }
      } else if (change <= -_minChangePercent && -delta >= minMove) {
        if (dropped == null ||
            -delta > dropped.previousAmount - dropped.amount) {
          dropped = s;
        }
      }
    }
    if (grew != null) {
      return loc.insightCategoryGrew(
        grew.name,
        grew.changePercent!.round().toString(),
      );
    }
    if (dropped != null) {
      return loc.insightCategoryDropped(
        dropped.name,
        dropped.changePercent!.abs().round().toString(),
      );
    }
    return null;
  }

  /// Запасная палитра для категорий с одинаковым цветом, чтобы сегменты
  /// диаграммы и легенда не сливались.
  static const List<int> _fallbackColors = [
    0xFF6366F1, // indigo
    0xFF0EA5E9, // sky
    0xFF8B5CF6, // violet
    0xFF14B8A6, // teal
    0xFFEAB308, // yellow
    0xFF84CC16, // lime
    0xFFF43F5E, // rose
    0xFF06B6D4, // cyan
    0xFFA855F7, // purple
    0xFF22C55E, // green
  ];

  static void _ensureDistinctColors(List<AnalyticsSlice> slices) {
    final used = <int>{};
    for (var i = 0; i < slices.length; i++) {
      final s = slices[i];
      if (used.add(s.colorHex)) continue;
      final replacement = _fallbackColors.firstWhere(
        (c) => !used.contains(c),
        orElse: () => s.colorHex,
      );
      used.add(replacement);
      slices[i] = AnalyticsSlice(
        categoryId: s.categoryId,
        name: s.name,
        amount: s.amount,
        colorHex: replacement,
        previousAmount: s.previousAmount,
      );
    }
  }
}
