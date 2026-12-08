import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lumina/core/theme/lumina_colors.dart';
import 'package:lumina/core/widgets/lumina_dialog.dart';
import 'package:lumina/features/settings/presentation/cubits/theme_cubit.dart';
import 'package:lumina/features/settings/presentation/widgets/settings_tile.dart';
import 'package:lumina/l10n/app_localizations.dart';

class ThemeSettingsTile extends StatelessWidget {
  const ThemeSettingsTile({super.key});

  static String _label(AppLocalizations loc, ThemeMode mode) => switch (mode) {
        ThemeMode.system => loc.themeSystem,
        ThemeMode.light => loc.themeLight,
        ThemeMode.dark => loc.themeDark,
      };

  static IconData _icon(ThemeMode mode) => switch (mode) {
        ThemeMode.system => Icons.brightness_auto_rounded,
        ThemeMode.light => Icons.light_mode_rounded,
        ThemeMode.dark => Icons.dark_mode_rounded,
      };

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final mode = context.watch<ThemeCubit>().state;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final secondaryText =
        isDark ? LuminaColors.darkTextSecondary : LuminaColors.textSecondary;

    return SettingsTile(
      icon: _icon(mode),
      iconColor: const Color(0xFF6366F1),
      title: loc.appearance,
      trailing: Text(_label(loc, mode), style: TextStyle(color: secondaryText)),
      onTap: () {
        HapticFeedback.lightImpact();
        _openDialog(context, mode);
      },
    );
  }

  void _openDialog(BuildContext context, ThemeMode current) {
    final cubit = context.read<ThemeCubit>();
    final loc = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final mainText = isDark ? LuminaColors.darkTextMain : LuminaColors.textMain;

    showLuminaDialog<void>(
      context: context,
      child: Builder(
        builder: (dialogContext) => Padding(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  loc.appearance,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: mainText,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              for (final mode in ThemeMode.values)
                ListTile(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  selected: mode == current,
                  selectedTileColor:
                      LuminaColors.primary.withValues(alpha: 0.12),
                  leading: Icon(
                    _icon(mode),
                    color: mode == current ? LuminaColors.primary : mainText,
                  ),
                  title: Text(
                    _label(loc, mode),
                    style: TextStyle(
                      fontWeight:
                          mode == current ? FontWeight.w700 : FontWeight.w500,
                      color: mode == current ? LuminaColors.primary : mainText,
                    ),
                  ),
                  trailing: mode == current
                      ? const Icon(
                          Icons.check_rounded,
                          color: LuminaColors.primary,
                        )
                      : null,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    Navigator.of(dialogContext).pop();
                    cubit.setThemeMode(mode);
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}
