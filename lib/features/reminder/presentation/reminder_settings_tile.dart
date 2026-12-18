import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lumina/core/theme/lumina_colors.dart';
import 'package:lumina/features/reminder/data/reminder_service.dart';
import 'package:lumina/features/settings/presentation/widgets/settings_tile.dart';
import 'package:lumina/l10n/app_localizations.dart';

String reminderTimeLabel(BuildContext context, ReminderConfig c) {
  return MaterialLocalizations.of(context).formatTimeOfDay(
    TimeOfDay(hour: c.hour, minute: c.minute),
    alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
  );
}

/// Turns the reminder on (asking for permission) and shows a snackbar.
/// Shared by Settings and the dashboard prompt.
Future<void> enableReminder(BuildContext context) async {
  final loc = AppLocalizations.of(context)!;
  final messenger = ScaffoldMessenger.of(context);
  final ok = await ReminderService.instance.enable();
  if (!context.mounted) return;
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? loc.reminderEnabled(
                  reminderTimeLabel(
                    context,
                    ReminderService.instance.config.value,
                  ),
                )
              : loc.reminderPermissionDenied,
        ),
      ),
    );
}

/// "Evening reminder" switch, plus the time once it is on.
class ReminderSettingsTiles extends StatelessWidget {
  const ReminderSettingsTiles({super.key});

  Future<void> _pickTime(BuildContext context, ReminderConfig c) async {
    HapticFeedback.lightImpact();
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: c.hour, minute: c.minute),
    );
    if (picked == null) return;
    await ReminderService.instance.setTime(picked.hour, picked.minute);
  }

  Future<void> _toggle(BuildContext context, bool on) async {
    HapticFeedback.selectionClick();
    if (on) {
      await enableReminder(context);
    } else {
      await ReminderService.instance.disable();
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    return ValueListenableBuilder<ReminderConfig>(
      valueListenable: ReminderService.instance.config,
      builder: (context, c, _) {
        final time = reminderTimeLabel(context, c);
        return Column(
          children: [
            SettingsTile(
              icon: Icons.notifications_active_outlined,
              iconColor: LuminaColors.primary,
              title: loc.reminderTitle,
              subtitle:
                  c.enabled ? loc.reminderHintOn(time) : loc.reminderHintOff,
              onTap: () => _toggle(context, !c.enabled),
              trailing: Switch(
                value: c.enabled,
                onChanged: (v) => _toggle(context, v),
              ),
            ),
            if (c.enabled)
              SettingsTile(
                icon: Icons.schedule_rounded,
                iconColor: LuminaColors.primary,
                title: loc.reminderTime,
                onTap: () => _pickTime(context, c),
                trailing: Text(
                  time,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: LuminaColors.primary,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
