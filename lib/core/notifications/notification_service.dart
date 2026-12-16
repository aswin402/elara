import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

/// Gentle, opt-in local daily reminder scheduling via flutter_local_notifications.
abstract interface class ReminderNotificationService {
  Future<void> initialize();
  Future<bool> scheduleDailyReminder({required int hour, required int minute});
  Future<void> cancelDailyReminder();
}

class LocalReminderNotificationService implements ReminderNotificationService {
  LocalReminderNotificationService({
    FlutterLocalNotificationsPlugin? plugin,
  }) : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  static const int _dailyReminderId = 1001;
  static const String _channelId = 'elara_daily_reminder';
  static const String _channelName = 'Daily Vocabulary Reminder';
  static const String _channelDesc =
      'A gentle daily nudge for your five-minute ELARA reading session.';

  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;

  bool get _isMobilePlatform =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  @override
  Future<void> initialize() async {
    if (_initialized || !_isMobilePlatform) return;
    try {
      tz.initializeTimeZones();
      const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
      const darwinSettings = DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      );
      const settings = InitializationSettings(
        android: androidSettings,
        iOS: darwinSettings,
      );
      await _plugin.initialize(settings);
      _initialized = true;
    } catch (_) {
      // Gracefully ignore in headless or unsupported environments.
    }
  }

  @override
  Future<bool> scheduleDailyReminder({
    required int hour,
    required int minute,
  }) async {
    if (!_isMobilePlatform) return true;
    try {
      await initialize();
      if (defaultTargetPlatform == TargetPlatform.android) {
        final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
        await androidPlugin?.requestNotificationsPermission();
      } else if (defaultTargetPlatform == TargetPlatform.iOS) {
        final iosPlugin = _plugin.resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>();
        await iosPlugin?.requestPermissions(
          alert: true,
          badge: false,
          sound: true,
        );
      }

      final now = tz.TZDateTime.now(tz.local);
      var scheduled = tz.TZDateTime(
        tz.local,
        now.year,
        now.month,
        now.day,
        hour,
        minute,
      );
      if (scheduled.isBefore(now)) {
        scheduled = scheduled.add(const Duration(days: 1));
      }

      const details = NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          _channelName,
          channelDescription: _channelDesc,
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentSound: true,
        ),
      );

      await _plugin.zonedSchedule(
        _dailyReminderId,
        'ELARA',
        'Your quiet daily words are ready. A little better every day.',
        scheduled,
        details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: DateTimeComponents.time,
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> cancelDailyReminder() async {
    if (!_isMobilePlatform) return;
    try {
      await _plugin.cancel(_dailyReminderId);
    } catch (_) {
      // Safe no-op.
    }
  }
}
