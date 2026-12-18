import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  NotificationService._internal();
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  /// Payload of a notification that should open the "add expense" screen.
  static const openAddPayload = 'open_add';

  /// Set by the app once the router exists: opens the "add expense" screen.
  void Function()? onOpenAdd;

  static bool get _isSupported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  /// Не запрашивает разрешения: это делается отдельно, в нужный момент.
  Future<void> initNotification() async {
    if (_initialized || !_isSupported) return;
    try {
      await _plugin.initialize(
        const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
          iOS: DarwinInitializationSettings(
            requestAlertPermission: false,
            requestBadgePermission: false,
            requestSoundPermission: false,
          ),
        ),
        onDidReceiveNotificationResponse: (response) {
          if (response.payload == openAddPayload) onOpenAdd?.call();
        },
      );
      _initialized = true;
    } catch (e, st) {
      debugPrint('NotificationService init failed: $e\n$st');
    }
  }

  /// Вызывать, когда пользователь включает уведомления (например, лимиты).
  Future<bool> requestPermission() async {
    if (!_initialized) return false;
    try {
      if (defaultTargetPlatform == TargetPlatform.android) {
        final android = _plugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
        return await android?.requestNotificationsPermission() ?? false;
      }
      final ios = _plugin.resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin>();
      return await ios?.requestPermissions(
            alert: true,
            badge: true,
            sound: true,
          ) ??
          false;
    } catch (e, st) {
      debugPrint('Notification permission error: $e\n$st');
      return false;
    }
  }

  Future<void> showNotification({
    required int id,
    required String title,
    required String body,
    String channelName = 'Lumina',
    String channelDescription = 'Budget alerts',
  }) async {
    if (!_initialized) return;
    try {
      await _plugin.show(
        id,
        title,
        body,
        NotificationDetails(
          android: AndroidNotificationDetails(
            'lumina_channel_id',
            channelName,
            channelDescription: channelDescription,
            importance: Importance.high,
            priority: Priority.high,
          ),
          iOS: const DarwinNotificationDetails(),
        ),
      );
    } catch (e, st) {
      debugPrint('showNotification failed: $e\n$st');
    }
  }

  /// The payload of the notification that launched the app, once.
  Future<String?> takeLaunchPayload() async {
    if (!_initialized) return null;
    try {
      final details = await _plugin.getNotificationAppLaunchDetails();
      if (details?.didNotificationLaunchApp != true) return null;
      return details?.notificationResponse?.payload;
    } catch (_) {
      return null;
    }
  }

  /// A notification every day at the time of [firstAt], starting at
  /// [firstAt] itself. Inexact on Android: no exact-alarm permission.
  /// Stored in UTC, so the caller reschedules it on each app start to
  /// follow summer/winter time.
  Future<void> scheduleDaily({
    required int id,
    required String title,
    required String body,
    required DateTime firstAt,
    String? payload,
  }) async {
    if (!_initialized) return;
    try {
      await _plugin.zonedSchedule(
        id,
        title,
        body,
        tz.TZDateTime.from(firstAt, tz.UTC),
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'lumina_reminder',
            'Daily reminder',
            channelDescription: 'Evening reminder to log spending',
          ),
          iOS: DarwinNotificationDetails(),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: DateTimeComponents.time,
        payload: payload,
      );
    } catch (e, st) {
      debugPrint('scheduleDaily failed: $e\n$st');
    }
  }

  Future<void> cancel(int id) async {
    if (!_initialized) return;
    try {
      await _plugin.cancel(id);
    } catch (e, st) {
      debugPrint('cancel notification failed: $e\n$st');
    }
  }
}
