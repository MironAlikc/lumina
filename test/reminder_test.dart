import 'package:flutter_test/flutter_test.dart';
import 'package:lumina/features/reminder/data/reminder_service.dart';

void main() {
  const config = ReminderConfig(enabled: true, hour: 20, minute: 30);

  test('fires tonight when nothing is logged yet', () {
    final next = ReminderService.nextFire(
      config,
      now: DateTime(2026, 12, 18, 9, 0),
      loggedToday: false,
    );
    expect(next, DateTime(2026, 12, 18, 20, 30));
  });

  test('skips today once something is logged', () {
    final next = ReminderService.nextFire(
      config,
      now: DateTime(2026, 12, 18, 9, 0),
      loggedToday: true,
    );
    expect(next, DateTime(2026, 12, 19, 20, 30));
  });

  test('moves to tomorrow after the time has passed, across months', () {
    final next = ReminderService.nextFire(
      config,
      now: DateTime(2026, 12, 31, 21, 0),
      loggedToday: false,
    );
    expect(next, DateTime(2027, 1, 1, 20, 30));
  });
}
