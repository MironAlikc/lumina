import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:lumina/core/database/hive_client.dart';
import 'package:lumina/core/services/notification_service.dart';

@immutable
class ReminderConfig {
  const ReminderConfig({
    required this.enabled,
    required this.hour,
    required this.minute,
  });

  final bool enabled;
  final int hour;
  final int minute;

  ReminderConfig copyWith({bool? enabled, int? hour, int? minute}) {
    return ReminderConfig(
      enabled: enabled ?? this.enabled,
      hour: hour ?? this.hour,
      minute: minute ?? this.minute,
    );
  }
}

/// The evening "log your spending" reminder: on/off and the time.
/// Off until the person turns it on; scheduling itself is done by
/// [ReminderScheduler], which knows the texts and today's records.
class ReminderService {
  ReminderService._();
  static final ReminderService instance = ReminderService._();

  static const notificationId = 7001;
  static const defaultHour = 20;
  static const defaultMinute = 30;

  static const _enabledKey = 'reminder_enabled';
  static const _hourKey = 'reminder_hour';
  static const _minuteKey = 'reminder_minute';
  static const _promptKey = 'reminder_prompt_dismissed';

  Box<dynamic>? get _box => Hive.isBoxOpen(HiveClient.settingsBox)
      ? Hive.box<dynamic>(HiveClient.settingsBox)
      : null;

  late final ValueNotifier<ReminderConfig> config = ValueNotifier(_load());

  ReminderConfig _load() {
    final box = _box;
    return ReminderConfig(
      enabled: box?.get(_enabledKey) == true,
      hour: (box?.get(_hourKey) as int?) ?? defaultHour,
      minute: (box?.get(_minuteKey) as int?) ?? defaultMinute,
    );
  }

  bool get promptDismissed => _box?.get(_promptKey) == true;

  Future<void> dismissPrompt() async => _box?.put(_promptKey, true);

  /// Asks for permission first. False if the person refused it.
  Future<bool> enable() async {
    final granted = await NotificationService().requestPermission();
    if (!granted) return false;
    await _box?.put(_enabledKey, true);
    await dismissPrompt();
    config.value = config.value.copyWith(enabled: true);
    return true;
  }

  Future<void> disable() async {
    await _box?.put(_enabledKey, false);
    config.value = config.value.copyWith(enabled: false);
    await NotificationService().cancel(notificationId);
  }

  Future<void> setTime(int hour, int minute) async {
    await _box?.put(_hourKey, hour);
    await _box?.put(_minuteKey, minute);
    config.value = config.value.copyWith(hour: hour, minute: minute);
  }

  /// When the next reminder should fire: today at the set time, unless
  /// that has passed or something is already logged today.
  static DateTime nextFire(
    ReminderConfig c, {
    required DateTime now,
    required bool loggedToday,
  }) {
    var at = DateTime(now.year, now.month, now.day, c.hour, c.minute);
    if (loggedToday || !at.isAfter(now)) {
      at = DateTime(now.year, now.month, now.day + 1, c.hour, c.minute);
    }
    return at;
  }
}
