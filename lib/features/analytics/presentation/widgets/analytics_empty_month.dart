import 'package:flutter/material.dart';
import 'package:lumina/core/theme/lumina_colors.dart';
import 'package:lumina/l10n/app_localizations.dart';

class AnalyticsEmptyMonth extends StatelessWidget {
  const AnalyticsEmptyMonth({super.key});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final mainText = isDark ? LuminaColors.darkTextMain : LuminaColors.textMain;
    final secondaryText =
        isDark ? LuminaColors.darkTextSecondary : LuminaColors.textSecondary;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Column(
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: LuminaColors.accent.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.insights_rounded,
              size: 34,
              color: LuminaColors.accent,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            loc.noExpensesForMonth,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: mainText,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            loc.analyticsEmptyHint,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: secondaryText),
          ),
        ],
      ),
    );
  }
}
