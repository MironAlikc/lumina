import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lumina/core/constants/app_tabs.dart';
import 'package:lumina/core/theme/lumina_colors.dart';
import 'package:lumina/core/theme/lumina_dimensions.dart';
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

    final inactiveIconColor =
        isDark ? LuminaColors.darkTextSecondary : LuminaColors.textSecondary;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: isDark ? LuminaColors.darkSurface : LuminaColors.surface,
        borderRadius: BorderRadius.circular(LuminaDimensions.navBarHeight / 2),
        border: Border.all(
          color: isDark ? LuminaColors.darkBorder : LuminaColors.border,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.4 : 0.08),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        type: MaterialType.transparency,
        child: SizedBox(
          height: LuminaDimensions.navBarHeight,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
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
                  icon: Icons.bar_chart_rounded,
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
    final accent = Theme.of(context).colorScheme.primary;

    return Expanded(
      child: Tooltip(
        message: tooltip,
        excludeFromSemantics: true,
        child: Semantics(
          button: true,
          selected: isActive,
          label: tooltip,
          child: InkResponse(
            radius: 32,
            onTap: () {
              HapticFeedback.lightImpact();
              onSelected(tab);
            },
            child: Center(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOut,
                width: 48,
                height: 40,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: isActive ? 0.14 : 0),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Icon(
                  icon,
                  size: 26,
                  color: isActive ? accent : inactiveColor,
                ),
              ),
            ),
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
      excludeFromSemantics: true,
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
