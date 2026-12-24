import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:lumina/core/theme/lumina_colors.dart';
import 'package:lumina/core/theme/lumina_palette.dart';
import 'package:lumina/core/utils/money.dart';
import 'package:lumina/features/analytics/presentation/cubits/analytics_state.dart';

class AnalyticsTrendChart extends StatelessWidget {
  const AnalyticsTrendChart({
    super.key,
    required this.state,
    required this.currencySymbol,
    required this.height,
    required this.onHorizontalDragEnd,
  });

  final AnalyticsState state;
  final String currencySymbol;
  final double height;
  final GestureDragEndCallback onHorizontalDragEnd;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toString();
    final palette = context.palette;

    // ~4 grid lines whatever the amounts are. A fixed interval of 1 drew a
    // line per currency unit: thousands of lines for a normal month.
    // Days that have not come yet are not days without spending.
    final now = DateTime.now();
    final month = state.selectedDate;
    final isCurrentMonth = month.year == now.year && month.month == now.month;
    final points = [
      for (final p in state.dailyPoints)
        if (!isCurrentMonth || p.day <= now.day) p,
    ];

    var maxAmount = 0.0;
    for (final p in points) {
      if (p.amount > maxAmount) maxAmount = p.amount;
    }
    final gridInterval = maxAmount > 0 ? maxAmount / 4 : 1.0;

    return GestureDetector(
      onHorizontalDragEnd: onHorizontalDragEnd,
      child: SizedBox(
        height: height,
        child: LineChart(
          LineChartData(
            minX: 1,
            maxX: math.max(state.dailyPoints.length, 2).toDouble(),
            minY: 0,
            gridData: FlGridData(
              show: true,
              drawVerticalLine: false,
              horizontalInterval: gridInterval,
              getDrawingHorizontalLine: (_) => FlLine(
                color: palette.border,
                strokeWidth: 1,
                dashArray: const [5, 5],
              ),
            ),
            lineTouchData: LineTouchData(
              touchTooltipData: LineTouchTooltipData(
                getTooltipColor: (_) => LuminaColors.accent,
                getTooltipItems: (spots) {
                  return spots.map((spot) {
                    return LineTooltipItem(
                      Money.format(spot.y, locale, symbol: currencySymbol),
                      const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    );
                  }).toList();
                },
              ),
              getTouchedSpotIndicator: (barData, indexes) {
                return indexes.map((_) {
                  return TouchedSpotIndicatorData(
                    FlLine(
                      color: LuminaColors.accent.withValues(alpha: 0.3),
                      strokeWidth: 2,
                    ),
                    FlDotData(
                      getDotPainter: (spot, percent, bar, index) {
                        return FlDotCirclePainter(
                          radius: 5,
                          color: LuminaColors.accent,
                          strokeWidth: 2,
                          strokeColor: palette.surface,
                        );
                      },
                    ),
                  );
                }).toList();
              },
            ),
            titlesData: FlTitlesData(
              rightTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              topTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              leftTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 28,
                  interval: 5,
                  getTitlesWidget: (value, meta) {
                    final day = value.toInt();
                    // fl_chart adds the last day too ("30" "31" collide).
                    if (day != 1 && day % 5 != 0) {
                      return const SizedBox.shrink();
                    }
                    return Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        value.toInt().toString(),
                        style: TextStyle(
                          color: palette.textSecondary,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            borderData: FlBorderData(show: false),
            lineBarsData: [
              LineChartBarData(
                spots: points
                    .map((p) => FlSpot(p.day.toDouble(), p.amount))
                    .toList(),
                isCurved: true,
                curveSmoothness: 0.25,
                // Days without spending are 0: keep the curve from dipping
                // below zero between them.
                preventCurveOverShooting: true,
                color: LuminaColors.accent,
                barWidth: 3.5,
                isStrokeCapRound: true,
                isStrokeJoinRound: true,
                dotData: const FlDotData(show: false),
                belowBarData: BarAreaData(
                  show: true,
                  color: LuminaColors.accent.withValues(alpha: 0.15),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
