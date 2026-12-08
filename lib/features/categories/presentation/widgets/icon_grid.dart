import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lumina/core/theme/lumina_colors.dart';
import 'package:lumina/core/theme/lumina_dimensions.dart';
import 'package:lumina/l10n/app_localizations.dart';

class IconGrid extends StatelessWidget {
  const IconGrid({
    super.key,
    required this.selectedIcon,
    required this.activeColor,
    required this.onChanged,
  });

  final String selectedIcon;
  final int activeColor;
  final ValueChanged<String> onChanged;

  static const Map<String, IconData> _iconsMap = {
    'health': Icons.medical_services_rounded,
    'education': Icons.school_rounded,
    'home': Icons.home_rounded,
    'food': Icons.fastfood_rounded,
    'transport': Icons.directions_car_rounded,
    'shopping': Icons.local_mall_rounded,
    'entertainment': Icons.confirmation_number_rounded,
    'work': Icons.work_rounded,
    'sport': Icons.fitness_center_rounded,
    'gifts': Icons.card_giftcard_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final secondaryText =
        isDark ? LuminaColors.darkTextSecondary : LuminaColors.textSecondary;
    final unselectedBg =
        isDark ? LuminaColors.darkSurface : LuminaColors.surface;
    final borderColor = isDark ? LuminaColors.darkBorder : LuminaColors.border;

    final entries = _iconsMap.entries.toList(growable: false);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          loc.goalsIconLabel.toUpperCase(),
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: secondaryText,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: LuminaDimensions.paddingS),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: entries.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 5,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
          ),
          itemBuilder: (context, index) {
            final entry = entries[index];
            final isSelected = selectedIcon == entry.key;

            return _IconItem(
              iconData: entry.value,
              isSelected: isSelected,
              activeColor: Color(activeColor),
              unselectedBg: unselectedBg,
              borderColor: borderColor,
              unselectedIconColor: secondaryText,
              isDark: isDark,
              onTap: () {
                HapticFeedback.lightImpact();
                onChanged(entry.key);
              },
            );
          },
        ),
      ],
    );
  }
}

class _IconItem extends StatelessWidget {
  const _IconItem({
    required this.iconData,
    required this.isSelected,
    required this.activeColor,
    required this.unselectedBg,
    required this.borderColor,
    required this.unselectedIconColor,
    required this.isDark,
    required this.onTap,
  });

  final IconData iconData;
  final bool isSelected;
  final Color activeColor;
  final Color unselectedBg;
  final Color borderColor;
  final Color unselectedIconColor;
  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: isSelected ? activeColor : unselectedBg,
          shape: BoxShape.circle,
          border: Border.all(
            color: isSelected ? Colors.transparent : borderColor,
            width: 1.5,
          ),
          boxShadow: [
            if (isSelected)
              BoxShadow(
                color: activeColor.withValues(alpha: 0.35),
                blurRadius: 8,
                offset: const Offset(0, 3),
              )
            else
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.02),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
          ],
        ),
        child: Icon(
          iconData,
          color: isSelected ? Colors.white : unselectedIconColor,
          size: 22,
        ),
      ),
    );
  }
}
