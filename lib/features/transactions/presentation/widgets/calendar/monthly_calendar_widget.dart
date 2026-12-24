import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:lumina/core/theme/lumina_colors.dart';
import 'package:lumina/core/theme/lumina_dimensions.dart';
import 'package:lumina/core/utils/money.dart';
import 'package:lumina/features/categories/data/models/custom_category_model.dart';
import 'package:lumina/features/transactions/data/models/history_expense_model.dart';
import 'package:lumina/features/transactions/presentation/widgets/transaction_tile.dart';
import 'package:lumina/l10n/app_localizations.dart';

class MonthlyCalendarWidget extends StatefulWidget {
  const MonthlyCalendarWidget({
    super.key,
    required this.monthRecords,
    required this.categories,
    required this.month,
    required this.year,
    required this.currencySymbol,
    required this.onDeleteTransaction,
    required this.onEditTransaction,
  });

  final List<HistoryExpenseModel> monthRecords;
  final List<CustomCategory> categories;
  final int month;
  final int year;
  final String currencySymbol;
  final ValueChanged<HistoryExpenseModel> onDeleteTransaction;
  final ValueChanged<HistoryExpenseModel> onEditTransaction;

  @override
  State<MonthlyCalendarWidget> createState() => _MonthlyCalendarWidgetState();
}

class _MonthlyCalendarWidgetState extends State<MonthlyCalendarWidget> {
  DateTime? _selectedDay;

  @override
  void initState() {
    super.initState();
    _selectedDay = _defaultDayFor(
      widget.year,
      widget.month,
      widget.monthRecords,
    );
  }

  @override
  void didUpdateWidget(covariant MonthlyCalendarWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    final monthChanged =
        oldWidget.month != widget.month || oldWidget.year != widget.year;
    final selectionStale = _selectedDay == null ||
        _selectedDay!.year != widget.year ||
        _selectedDay!.month != widget.month;
    if (monthChanged || selectionStale) {
      _selectedDay = _defaultDayFor(
        widget.year,
        widget.month,
        widget.monthRecords,
      );
    }
  }

  DateTime _defaultDayFor(
    int year,
    int month,
    List<HistoryExpenseModel> records,
  ) {
    final now = DateTime.now();
    if (now.month == month && now.year == year) {
      final hasToday = records.any(
        (r) =>
            r.date.year == year &&
            r.date.month == month &&
            r.date.day == now.day,
      );
      if (hasToday) return DateTime(now.year, now.month, now.day);
    }
    if (records.isNotEmpty) {
      var latestDay = records.first.date.day;
      for (final r in records) {
        if (r.date.day > latestDay) latestDay = r.date.day;
      }
      return DateTime(year, month, latestDay);
    }
    if (now.month == month && now.year == year) {
      return DateTime(now.year, now.month, now.day);
    }
    return DateTime(year, month, 1);
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toString();
    final now = DateTime.now();
    final daysInMonth = DateUtils.getDaysInMonth(widget.year, widget.month);
    final firstDayOfWeek = DateTime(widget.year, widget.month, 1).weekday;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final surfaceColor =
        isDark ? LuminaColors.darkSurface : LuminaColors.surface;
    final borderColor = isDark ? LuminaColors.darkBorder : LuminaColors.border;
    final mainText = isDark ? LuminaColors.darkTextMain : LuminaColors.textMain;
    final secondaryText =
        isDark ? LuminaColors.darkTextSecondary : LuminaColors.textSecondary;

    final dayMap = <int, List<HistoryExpenseModel>>{};
    for (final record in widget.monthRecords) {
      dayMap.putIfAbsent(record.date.day, () => []).add(record);
    }

    final selectedDayRecords = _selectedDay != null
        ? (dayMap[_selectedDay!.day] ?? const <HistoryExpenseModel>[])
        : const <HistoryExpenseModel>[];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _weekdayLabel(loc.mon, secondaryText),
              _weekdayLabel(loc.tue, secondaryText),
              _weekdayLabel(loc.wed, secondaryText),
              _weekdayLabel(loc.thu, secondaryText),
              _weekdayLabel(loc.fri, secondaryText),
              _weekdayLabel(loc.sat, secondaryText),
              _weekdayLabel(loc.sun, secondaryText),
            ],
          ),
          const SizedBox(height: 8),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: 6,
              crossAxisSpacing: 6,
              childAspectRatio: 0.85,
            ),
            itemCount: (firstDayOfWeek - 1) + daysInMonth,
            itemBuilder: (context, index) {
              if (index < firstDayOfWeek - 1) {
                return const SizedBox.shrink();
              }

              final day = index - (firstDayOfWeek - 1) + 1;
              final date = DateTime(widget.year, widget.month, day);
              final dayRecords = dayMap[day] ?? const <HistoryExpenseModel>[];
              final isToday = date.year == now.year &&
                  date.month == now.month &&
                  date.day == now.day;
              final isSelected = _selectedDay != null &&
                  _selectedDay!.year == date.year &&
                  _selectedDay!.month == date.month &&
                  _selectedDay!.day == date.day;

              var dayExpenseSum = 0.0;
              var dayIncomeSum = 0.0;
              for (final r in dayRecords) {
                if (r.type == TransactionType.expense) {
                  dayExpenseSum += r.price;
                } else if (r.type == TransactionType.income) {
                  dayIncomeSum += r.price;
                }
              }

              return InkWell(
                onTap: () {
                  HapticFeedback.selectionClick();
                  setState(() => _selectedDay = date);
                },
                borderRadius: LuminaDimensions.borderRadiusMedium,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? LuminaColors.primary.withValues(alpha: 0.15)
                        : surfaceColor,
                    borderRadius: LuminaDimensions.borderRadiusMedium,
                    border: Border.all(
                      color: isSelected || isToday
                          ? LuminaColors.primary
                          : borderColor.withValues(alpha: 0.6),
                      width: isSelected ? 1.6 : (isToday ? 1.2 : 1.0),
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '$day',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight:
                              isSelected ? FontWeight.bold : FontWeight.w500,
                          fontFeatures: const [FontFeature.tabularFigures()],
                          color: isSelected ? LuminaColors.primary : mainText,
                        ),
                      ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (dayIncomeSum > 0)
                            _amountLabel(
                              '+${Money.format(dayIncomeSum, locale)}',
                              LuminaColors.accent,
                            ),
                          if (dayExpenseSum > 0)
                            _amountLabel(
                              '\u2212${Money.format(dayExpenseSum, locale)}',
                              LuminaColors.error,
                            ),
                          if (dayIncomeSum <= 0 && dayExpenseSum <= 0)
                            const SizedBox(height: 10),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 20),
          if (_selectedDay != null) ...[
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                DateFormat.yMMMMd(locale).format(_selectedDay!),
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: mainText,
                ),
              ),
            ),
            if (selectedDayRecords.isEmpty)
              Padding(
                padding: const EdgeInsets.all(24),
                child: Center(
                  child: Text(
                    loc.noExpensesForPeriod,
                    style: TextStyle(color: secondaryText, fontSize: 14),
                  ),
                ),
              )
            else
              ListView.builder(
                padding: EdgeInsets.zero,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: selectedDayRecords.length,
                itemBuilder: (context, index) {
                  final transaction = selectedDayRecords[index];
                  final matchedCategory = widget.categories
                      .where((c) => c.id == transaction.categoryId)
                      .firstOrNull;

                  return TransactionTile(
                    record: transaction,
                    category: matchedCategory,
                    currencySymbol: widget.currencySymbol,
                    // Tap: details, long press: edit, swipe: delete
                    // with undo — same as the list, no extra buttons.
                    timeOnly: true,
                  );
                },
              ),
          ],
        ],
      ),
    );
  }

  Widget _weekdayLabel(String label, Color color) {
    return Expanded(
      child: Center(
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
      ),
    );
  }

  Widget _amountLabel(String text, Color color) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        text,
        maxLines: 1,
        style: TextStyle(
          fontSize: 9,
          fontWeight: FontWeight.bold,
          fontFeatures: const [FontFeature.tabularFigures()],
          color: color,
        ),
      ),
    );
  }
}
