import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../../app/constants/app_constants.dart';

/// Outcome of requesting and scheduling a local daily reminder.
enum ReminderScheduleResult {
  scheduled,
  permissionDenied,
  unsupported,
  failed,
}

/// Gentle, opt-in local daily reminder scheduling via flutter_local_notifications.
abstract interface class ReminderNotificationService {
  Future<void> initialize();
  Future<ReminderScheduleResult> scheduleDailyReminder({
    required int hour,
    required int minute,
  });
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
      'A gentle daily nudge for your ELARA vocabulary reading session.';

  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;
  Future<void>? _initFuture;

  bool get _isMobilePlatform =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  @override
  Future<void> initialize() {
    if (_initialized || !_isMobilePlatform) return Future.value();
    return _initFuture ??= _doInitialize();
  }

  Future<void> _doInitialize() async {
    try {
      tz.initializeTimeZones();
      _configureLocalTimezone();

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
    } catch (e) {
      _initFuture = null;
      if (kDebugMode) {
        debugPrint('[ELARA] Notification init skipped: $e');
      }
    }
  }

  /// Resolves the device's actual local timezone from `tz.timeZoneDatabase`
  /// using both `DateTime.now().timeZoneName` and `timeZoneOffset` so
  /// scheduled reminders fire in local time instead of UTC.
  void _configureLocalTimezone([DateTime? referenceNow]) {
    final now = referenceNow ?? DateTime.now();
    final location = resolveLocalLocation(now);
    if (location != null) {
      tz.setLocalLocation(location);
    }
  }

  @visibleForTesting
  static tz.Location? resolveLocalLocation(DateTime localNow) {
    final locations = tz.timeZoneDatabase.locations;
    if (locations.isEmpty) return null;

    final targetOffsetMs = localNow.timeZoneOffset.inMilliseconds;
    final targetName = localNow.timeZoneName.trim();
    final epochMs = localNow.millisecondsSinceEpoch;

    // 1. Exact IANA location key match (e.g. 'Asia/Kolkata', 'America/New_York').
    final direct = locations[targetName];
    if (direct != null && direct.timeZone(epochMs).offset == targetOffsetMs) {
      return direct;
    }

    // 2. Match both current abbreviation (e.g. 'IST', 'EST', 'PDT') and exact offset.
    tz.Location? offsetOnlyMatch;
    for (final loc in locations.values) {
      final zone = loc.timeZone(epochMs);
      if (zone.offset != targetOffsetMs) continue;
      if (zone.abbreviation.toUpperCase() == targetName.toUpperCase()) {
        return loc;
      }
      // Prefer canonical Area/City zones over Etc/* when falling back by offset.
      offsetOnlyMatch ??= loc;
      if (!loc.name.startsWith('Etc/') &&
          offsetOnlyMatch.name.startsWith('Etc/')) {
        offsetOnlyMatch = loc;
      }
    }
    return offsetOnlyMatch;
  }

  @override
  Future<ReminderScheduleResult> scheduleDailyReminder({
    required int hour,
    required int minute,
  }) async {
    if (hour < 0 || hour > 23 || minute < 0 || minute > 59) {
      return ReminderScheduleResult.failed;
    }
    if (!_isMobilePlatform) {
      return ReminderScheduleResult.unsupported;
    }

    try {
      await initialize();
      if (!_initialized) return ReminderScheduleResult.failed;

      // Refresh local timezone in case the user traveled since app launch.
      _configureLocalTimezone();

      final granted = await _requestNotificationPermission();
      if (!granted) {
        return ReminderScheduleResult.permissionDenied;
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
      // Use calendar-day increment (not Duration(days: 1)) for DST safety.
      if (!scheduled.isAfter(now)) {
        scheduled = tz.TZDateTime(
          tz.local,
          now.year,
          now.month,
          now.day + 1,
          hour,
          minute,
        );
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
        AppConstants.appName,
        'Your daily words are ready. ${AppConstants.tagline}',
        scheduled,
        details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: DateTimeComponents.time,
      );
      return ReminderScheduleResult.scheduled;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[ELARA] Notification schedule error: $e');
      }
      return ReminderScheduleResult.failed;
    }
  }

  Future<bool> _requestNotificationPermission() async {
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
        if (androidPlugin == null) return false;
        final result = await androidPlugin.requestNotificationsPermission();
        return result ?? true;
      case TargetPlatform.iOS:
        final iosPlugin = _plugin.resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>();
        if (iosPlugin == null) return false;
        final result = await iosPlugin.requestPermissions(
          alert: true,
          badge: false,
          sound: true,
        );
        return result ?? false;
      default:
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
