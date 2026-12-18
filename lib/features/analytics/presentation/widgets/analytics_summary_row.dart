import 'package:flutter/material.dart';
import 'package:lumina/core/theme/lumina_colors.dart';
import 'package:lumina/core/utils/money.dart';
import 'package:lumina/features/analytics/presentation/cubits/analytics_state.dart';
import 'package:lumina/l10n/app_localizations.dart';

/// Three numbers that summarise the month: spent, per day, vs last month.
class AnalyticsSummaryRow extends StatelessWidget {
  const AnalyticsSummaryRow({
    super.key,
    required this.state,
    required this.currencySymbol,
  });

  final AnalyticsState state;
  final String currencySymbol;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toString();
    final change = state.totalChangePercent;

    // Spending less is good news (green), spending more is red.
    final Color changeColor;
    final String changeText;
    if (change == null) {
      changeColor = LuminaColors.textSecondary;
      changeText = '—';
    } else if (change.round() == 0) {
      changeColor = LuminaColors.textSecondary;
      changeText = '0%';
    } else {
      changeColor = change > 0 ? LuminaColors.error : LuminaColors.success;
      changeText = '${change > 0 ? '+' : '−'}${change.abs().round()}%';
    }

    return Row(
      children: [
        Expanded(
          child: _Tile(
            label: loc.analyticsSpent,
            value:
                Money.format(state.totalSpent, locale, symbol: currencySymbol),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _Tile(
            label: loc.analyticsPerDay,
            value: Money.format(
              state.averagePerDay.roundToDouble(),
              locale,
              symbol: currencySymbol,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _Tile(
            label: loc.analyticsVsLastMonth,
            value: changeText,
            valueColor: changeColor,
          ),
        ),
      ],
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.label, required this.value, this.valueColor});

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? LuminaColors.darkSurface : LuminaColors.surface;
    final border = isDark ? LuminaColors.darkBorder : LuminaColors.border;
    final mainText = isDark ? LuminaColors.darkTextMain : LuminaColors.textMain;
    final secondaryText =
        isDark ? LuminaColors.darkTextSecondary : LuminaColors.textSecondary;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: border.withValues(alpha: 0.7)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: secondaryText,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              maxLines: 1,
              style: TextStyle(
                color: valueColor ?? mainText,
                fontSize: 15,
                fontWeight: FontWeight.w800,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
