import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lumina/core/theme/lumina_colors.dart';
import 'package:lumina/core/theme/lumina_dimensions.dart';
import 'package:lumina/core/theme/lumina_theme.dart';
import 'package:lumina/core/utils/money.dart';
import 'package:lumina/features/analytics/presentation/cubits/analytics_state.dart';

class AnalyticsLegend extends StatelessWidget {
  const AnalyticsLegend({
    super.key,
    required this.slices,
    required this.totalSpent,
    required this.currencySymbol,
    required this.onSliceTap,
    required this.onSliceLongPress,
  });

  final List<AnalyticsSlice> slices;
  final double totalSpent;
  final String currencySymbol;
  final ValueChanged<AnalyticsSlice> onSliceTap;
  final ValueChanged<AnalyticsSlice> onSliceLongPress;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toString();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? LuminaColors.darkSurface : LuminaColors.surface;
    final mainText = isDark ? LuminaColors.darkTextMain : LuminaColors.textMain;
    final secondaryText =
        isDark ? LuminaColors.darkTextSecondary : LuminaColors.textSecondary;
    final track = isDark
        ? LuminaColors.darkBorder
        : LuminaColors.border.withValues(alpha: 0.7);

    return Column(
      children: [
        for (final slice in slices)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: surface,
                borderRadius: LuminaDimensions.borderRadiusMedium,
                boxShadow: isDark ? const [] : LuminaTheme.subtleShadow,
              ),
              child: Material(
                type: MaterialType.transparency,
                child: InkWell(
                  onTap: () => onSliceTap(slice),
                  onLongPress: () {
                    HapticFeedback.mediumImpact();
                    onSliceLongPress(slice);
                  },
                  borderRadius: LuminaDimensions.borderRadiusMedium,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.circle,
                              size: 10,
                              color: Color(slice.colorHex),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                slice.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: mainText,
                                ),
                              ),
                            ),
                            if (slice.changePercent != null)
                              _ChangeChip(percent: slice.changePercent!),
                            const SizedBox(width: 8),
                            Text(
                              Money.format(
                                slice.amount,
                                locale,
                                symbol: currencySymbol,
                              ),
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: mainText,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                            Icon(
                              Icons.chevron_right_rounded,
                              size: 18,
                              color: secondaryText,
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const SizedBox(width: 20),
                            Expanded(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(3),
                                child: LinearProgressIndicator(
                                  value: (slice.percentOf(totalSpent) / 100)
                                      .clamp(0.0, 1.0),
                                  minHeight: 4,
                                  backgroundColor: track,
                                  valueColor: AlwaysStoppedAnimation(
                                    Color(slice.colorHex),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            SizedBox(
                              width: 44,
                              child: Text(
                                '${slice.percentOf(totalSpent).round()}%',
                                textAlign: TextAlign.right,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: secondaryText,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const SizedBox(width: 18),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// "↑ 18%" (red, spending grew) / "↓ 12%" (green, spending fell).
class _ChangeChip extends StatelessWidget {
  const _ChangeChip({required this.percent});

  final double percent;

  @override
  Widget build(BuildContext context) {
    final rounded = percent.round();
    if (rounded == 0) return const SizedBox.shrink();
    final up = rounded > 0;
    final color = up ? LuminaColors.error : LuminaColors.success;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            up ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded,
            size: 11,
            color: color,
          ),
          const SizedBox(width: 2),
          Text(
            '${rounded.abs()}%',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
