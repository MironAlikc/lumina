import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lumina/core/constants/app_tabs.dart';
import 'package:lumina/core/theme/lumina_colors.dart';
import 'package:lumina/core/theme/lumina_theme.dart';
import 'package:lumina/l10n/app_localizations.dart';

class LuminaNavBarWidget extends StatelessWidget {
  const LuminaNavBarWidget({
    super.key,
    required this.activeTab,
    required this.onTabSelected,
    required this.onAddPressed,
  });

  final AppTab activeTab;
  final ValueChanged<AppTab> onTabSelected;
  final VoidCallback onAddPressed;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final radius = BorderRadius.circular(32);
    final barColor = isDark
        ? LuminaColors.darkSurface.withValues(alpha: 0.99)
        : LuminaColors.cardMint.withValues(alpha: 0.99);
    final borderColor = isDark
        ? LuminaColors.darkBorder.withValues(alpha: 0.95)
        : LuminaColors.cardMintBorder.withValues(alpha: 0.9);
    final inactiveIconColor =
        isDark ? LuminaColors.darkTextSecondary : LuminaColors.textSecondary;

    return ClipRRect(
      borderRadius: radius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: barColor,
            borderRadius: radius,
            border: Border.all(color: borderColor),
            boxShadow: isDark
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.4),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ]
                : LuminaTheme.premiumShadow,
          ),
          child: SizedBox(
            height: 68,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _NavBarItem(
                  tab: AppTab.dashboard,
                  icon: Icons.grid_view_rounded,
                  tooltip: loc.navHome,
                  activeTab: activeTab,
                  inactiveColor: inactiveIconColor,
                  onSelected: onTabSelected,
                ),
                _NavBarItem(
                  tab: AppTab.analytics,
                  icon: Icons.analytics_outlined,
                  tooltip: loc.navAnalytics,
                  activeTab: activeTab,
                  inactiveColor: inactiveIconColor,
                  onSelected: onTabSelected,
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: _AddButton(onTap: onAddPressed, tooltip: loc.create),
                ),
                _NavBarItem(
                  tab: AppTab.history,
                  icon: Icons.receipt_long_rounded,
                  tooltip: loc.history,
                  activeTab: activeTab,
                  inactiveColor: inactiveIconColor,
                  onSelected: onTabSelected,
                ),
                _NavBarItem(
                  tab: AppTab.settings,
                  icon: Icons.settings_rounded,
                  tooltip: loc.navSettings,
                  activeTab: activeTab,
                  inactiveColor: inactiveIconColor,
                  onSelected: onTabSelected,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavBarItem extends StatelessWidget {
  const _NavBarItem({
    required this.tab,
    required this.icon,
    required this.tooltip,
    required this.activeTab,
    required this.inactiveColor,
    required this.onSelected,
  });

  final AppTab tab;
  final IconData icon;
  final String tooltip;
  final AppTab activeTab;
  final Color inactiveColor;
  final ValueChanged<AppTab> onSelected;

  @override
  Widget build(BuildContext context) {
    final isActive = activeTab == tab;
    final color = isActive ? LuminaColors.accent : inactiveColor;

    // Icon + short label: icons alone (a receipt for History?) are guesses.
    return Expanded(
      child: Semantics(
        button: true,
        selected: isActive,
        label: tooltip,
        excludeSemantics: true,
        child: InkResponse(
          radius: 36,
          onTap: () {
            HapticFeedback.lightImpact();
            onSelected(tab);
          },
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 22, color: color),
              const SizedBox(height: 3),
              Text(
                tooltip,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 10.5,
                  height: 1.1,
                  fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AddButton extends StatelessWidget {
  const _AddButton({required this.onTap, required this.tooltip});

  final VoidCallback onTap;
  final String tooltip;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        label: tooltip,
        child: Material(
          color: LuminaColors.accent,
          shape: const CircleBorder(),
          elevation: 4,
          shadowColor: LuminaColors.accent.withValues(alpha: 0.4),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: () {
              HapticFeedback.lightImpact();
              onTap();
            },
            child: const SizedBox(
              width: 48,
              height: 48,
              child: Icon(Icons.add, color: Colors.white, size: 24),
            ),
          ),
        ),
      ),
    );
  }
}
