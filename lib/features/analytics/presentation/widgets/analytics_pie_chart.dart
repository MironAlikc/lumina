import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lumina/core/theme/lumina_palette.dart';
import 'package:lumina/core/utils/money.dart';
import 'package:lumina/features/analytics/presentation/cubits/analytics_state.dart';
import 'package:lumina/l10n/app_localizations.dart';

class AnalyticsPieChart extends StatefulWidget {
  const AnalyticsPieChart({
    super.key,
    required this.state,
    required this.currencySymbol,
    required this.height,
    required this.centerRadius,
    required this.onSliceTap,
    required this.onSliceLongPress,
    required this.onHorizontalDragEnd,
  });

  final AnalyticsState state;
  final String currencySymbol;
  final double height;
  final double centerRadius;
  final ValueChanged<AnalyticsSlice> onSliceTap;
  final ValueChanged<AnalyticsSlice> onSliceLongPress;
  final GestureDragEndCallback onHorizontalDragEnd;

  @override
  State<AnalyticsPieChart> createState() => _AnalyticsPieChartState();
}

class _AnalyticsPieChartState extends State<AnalyticsPieChart> {
  int _touchedIndex = -1;

  bool _isValid(int index) => index >= 0 && index < widget.state.slices.length;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toString();
    final state = widget.state;

    // Диаметр центрального отверстия
    final innerDiameter = widget.centerRadius * 2;

    return GestureDetector(
      onHorizontalDragEnd: widget.onHorizontalDragEnd,
      child: SizedBox(
        height: widget.height,
        child: Stack(
          alignment: Alignment.center,
          children: [
            PieChart(
              PieChartData(
                sectionsSpace: 2,
                centerSpaceRadius: widget.centerRadius,
                pieTouchData: PieTouchData(
                  touchCallback: (event, response) {
                    final sectionIndex =
                        response?.touchedSection?.touchedSectionIndex ?? -1;

                    if (event is FlLongPressStart) {
                      if (_isValid(sectionIndex)) {
                        HapticFeedback.mediumImpact();
                        widget.onSliceLongPress(state.slices[sectionIndex]);
                      }
                      return;
                    }

                    if (!event.isInterestedForInteractions ||
                        sectionIndex < 0) {
                      setState(() => _touchedIndex = -1);
                      return;
                    }

                    setState(() => _touchedIndex = sectionIndex);

                    if (event is FlTapUpEvent && _isValid(sectionIndex)) {
                      widget.onSliceTap(state.slices[sectionIndex]);
                    }
                  },
                ),
                sections: state.slices.asMap().entries.map((entry) {
                  final isTouched = entry.key == _touchedIndex;
                  final slice = entry.value;
                  final percent = slice.percentOf(state.totalSpent);
                  return PieChartSectionData(
                    color: Color(slice.colorHex),
                    value: slice.amount,
                    title: percent >= 8 ? '${percent.toStringAsFixed(0)}%' : '',
                    radius: isTouched ? 65 : 52,
                    titleStyle: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  );
                }).toList(),
              ),
            ),
            // Строго ограничиваем область по размеру внутреннего кругадиаграммы
            SizedBox(
              width: innerDiameter * 0.92,
              height: innerDiameter * 0.92,
              child: Center(
                child: SingleChildScrollView(
                  physics: const NeverScrollableScrollPhysics(),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        loc.total,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: context.palette.textSecondary,
                          letterSpacing: 0.4,
                        ),
                      ),
                      const SizedBox(height: 1),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          Money.format(state.totalSpent, locale,
                              symbol: widget.currencySymbol),
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: context.palette.textMain,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
