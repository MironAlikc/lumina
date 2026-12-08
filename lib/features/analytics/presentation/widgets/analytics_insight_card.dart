import 'package:flutter/material.dart';
import 'package:lumina/core/theme/lumina_colors.dart';
import 'package:lumina/core/theme/lumina_dimensions.dart';

class AnalyticsInsightCard extends StatelessWidget {
  const AnalyticsInsightCard({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? LuminaColors.darkCardMint : LuminaColors.cardMint;
    final border =
        isDark ? LuminaColors.darkCardMintBorder : LuminaColors.cardMintBorder;
    final text = isDark ? LuminaColors.darkTextMain : LuminaColors.accentDeep;

    return Container(
      padding: const EdgeInsets.all(LuminaDimensions.paddingM),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: LuminaDimensions.borderRadiusMedium,
        border: Border.all(color: border.withValues(alpha: 0.7)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              color: LuminaColors.accent.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.lightbulb_outline_rounded,
              size: 18,
              color: LuminaColors.accent,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                message,
                style: TextStyle(
                  color: text,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  height: 1.35,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
