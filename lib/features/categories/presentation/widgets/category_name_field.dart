import 'package:flutter/material.dart';
import 'package:lumina/core/theme/lumina_colors.dart';
import 'package:lumina/core/theme/lumina_dimensions.dart';
import 'package:lumina/l10n/app_localizations.dart';

class CategoryNameField extends StatelessWidget {
  const CategoryNameField({super.key, required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surfaceColor =
        isDark ? LuminaColors.darkSurface : LuminaColors.surface;
    final mainText = isDark ? LuminaColors.darkTextMain : LuminaColors.textMain;
    final secondaryText =
        isDark ? LuminaColors.darkTextSecondary : LuminaColors.textSecondary;
    final borderColor = isDark ? LuminaColors.darkBorder : LuminaColors.border;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          loc.categoryName.toUpperCase(),
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: secondaryText,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: LuminaDimensions.paddingS),
        TextField(
          controller: controller,
          style: TextStyle(
            color: mainText,
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
          decoration: InputDecoration(
            hintText: loc.categoryNameHint,
            hintStyle: TextStyle(
              color: secondaryText.withValues(alpha: 0.65),
              fontSize: 15,
            ),
            filled: true,
            fillColor: surfaceColor,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: LuminaDimensions.paddingM,
              vertical: LuminaDimensions.paddingM,
            ),
            border: const OutlineInputBorder(
              borderRadius: LuminaDimensions.borderRadiusMedium,
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: LuminaDimensions.borderRadiusMedium,
              borderSide: BorderSide(color: borderColor, width: 1),
            ),
            focusedBorder: const OutlineInputBorder(
              borderRadius: LuminaDimensions.borderRadiusMedium,
              borderSide: BorderSide(color: LuminaColors.primary, width: 1.5),
            ),
          ),
        ),
      ],
    );
  }
}
