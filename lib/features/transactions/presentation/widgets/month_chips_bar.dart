import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:lumina/core/theme/lumina_colors.dart';
import 'package:lumina/features/transactions/presentation/cubits/history_cubit.dart';
import 'package:lumina/features/transactions/presentation/cubits/history_state.dart';
import 'package:lumina/l10n/app_localizations.dart';

class MonthChipsBar extends StatefulWidget {
  const MonthChipsBar({super.key});

  @override
  State<MonthChipsBar> createState() => _MonthChipsBarState();
}

class _MonthChipsBarState extends State<MonthChipsBar> {
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final month = context.read<HistoryCubit>().state.selectedMonth;
      _scrollToMonth(month);
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToMonth(int month) {
    if (!_scrollController.hasClients) return;
    const itemExtent = 64.0;
    final offset = ((month - 1) * itemExtent).clamp(
      0.0,
      _scrollController.position.maxScrollExtent,
    );
    _scrollController.animateTo(
      offset,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toString();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final unselectedBg =
        isDark ? LuminaColors.darkSurface : Colors.white.withValues(alpha: 0.9);
    final unselectedText = isDark
        ? LuminaColors.darkTextMain.withValues(alpha: 0.85)
        : LuminaColors.textMain.withValues(alpha: 0.8);

    return BlocListener<HistoryCubit, HistoryState>(
      listenWhen: (p, n) => p.selectedMonth != n.selectedMonth,
      listener: (_, state) => _scrollToMonth(state.selectedMonth),
      child: BlocBuilder<HistoryCubit, HistoryState>(
        buildWhen: (p, n) =>
            p.selectedMonth != n.selectedMonth ||
            p.selectedYear != n.selectedYear,
        builder: (context, historyState) {
          final chips = SizedBox(
            height: 38,
            child: ListView.builder(
              controller: _scrollController,
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.zero,
              itemCount: 12,
              itemBuilder: (context, index) {
                final monthNum = index + 1;
                final monthName = DateFormat.MMM(
                  locale,
                ).format(DateTime(historyState.selectedYear, monthNum, 1));
                final isSelected = historyState.selectedMonth == monthNum;

                return Padding(
                  padding: EdgeInsets.only(right: index < 11 ? 6 : 0),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () {
                      HapticFeedback.lightImpact();
                      context.read<HistoryCubit>().changeMonth(
                            monthNum,
                            historyState.selectedYear,
                          );
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected ? LuminaColors.accent : unselectedBg,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: isSelected
                            ? [
                                BoxShadow(
                                  color: LuminaColors.accent.withValues(
                                    alpha: 0.25,
                                  ),
                                  blurRadius: 8,
                                  offset: const Offset(0, 3),
                                ),
                              ]
                            : [
                                BoxShadow(
                                  color: Colors.black
                                      .withValues(alpha: isDark ? 0.2 : 0.015),
                                  blurRadius: 4,
                                  offset: const Offset(0, 1),
                                ),
                              ],
                      ),
                      child: Center(
                        child: Text(
                          monthName,
                          style: TextStyle(
                            color: isSelected ? Colors.white : unselectedText,
                            fontWeight:
                                isSelected ? FontWeight.w600 : FontWeight.w500,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          );

          return Row(
            children: [
              _YearStepper(
                year: historyState.selectedYear,
                month: historyState.selectedMonth,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: chips,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Compact "‹ 2026 ›" control: month chips only cover one year, so the year
/// has to be switchable right here (e.g. December from January).
class _YearStepper extends StatelessWidget {
  const _YearStepper({required this.year, required this.month});

  final int year;
  final int month;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg =
        isDark ? LuminaColors.darkSurface : Colors.white.withValues(alpha: 0.9);
    final text = isDark ? LuminaColors.darkTextMain : LuminaColors.textMain;

    void shift(int delta) {
      HapticFeedback.selectionClick();
      context.read<HistoryCubit>().changeMonth(month, year + delta);
    }

    Widget arrow(IconData icon, String tooltip, int delta) => IconButton(
          tooltip: tooltip,
          onPressed: () => shift(delta),
          icon: Icon(icon, size: 18, color: text),
          visualDensity: VisualDensity.compact,
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(minWidth: 28, minHeight: 38),
        );

    return Container(
      height: 38,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          arrow(Icons.chevron_left_rounded, loc.previousYear, -1),
          Text(
            '$year',
            style: TextStyle(
              color: text,
              fontWeight: FontWeight.w700,
              fontSize: 13,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          arrow(Icons.chevron_right_rounded, loc.nextYear, 1),
        ],
      ),
    );
  }
}
