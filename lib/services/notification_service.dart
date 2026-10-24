import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

/// Wraps `flutter_local_notifications` for the one reminder the app sends:
/// a daily "time to practise" nudge, at a time the user picks in Settings.
///
/// Uses **inexact** scheduling throughout (`AndroidScheduleMode.inexact`),
/// so no "exact alarm" permission is ever requested — a few minutes of
/// slack on a practice reminder doesn't matter, and asking for exact-alarm
/// permission for this would be asking for more than the feature needs.
class NotificationService {
  final _plugin = FlutterLocalNotificationsPlugin();
  static const _reminderNotificationId = 1001;
  bool _initialised = false;

  Future<void> _ensureInitialised() async {
    if (_initialised) return;
    tz_data.initializeTimeZones();
    try {
      final info = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(info.identifier));
    } catch (_) {
      // If the device's timezone name can't be read, fall back to UTC
      // rather than crashing — the reminder will just fire at the wrong
      // clock time until this succeeds on a later launch.
      tz.setLocalLocation(tz.getLocation('UTC'));
    }
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    await _plugin.initialize(
      settings: const InitializationSettings(android: androidInit),
    );
    _initialised = true;
  }

  /// Requests the Android 13+ notification permission. Call this only
  /// when the user turns reminders on — never at app startup — so the
  /// permission prompt has an obvious reason attached to it.
  Future<bool> requestPermission() async {
    await _ensureInitialised();
    final androidPlugin = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    final granted = await androidPlugin?.requestNotificationsPermission();
    return granted ?? true;
  }

  Future<void> scheduleDailyReminder({
    required int hour,
    required int minute,
  }) async {
    await _ensureInitialised();
    await _plugin.zonedSchedule(
      id: _reminderNotificationId,
      title: 'Time to practise',
      body: "A few minutes on today's harmonica node keeps the streak going.",
      scheduledDate: _nextInstanceOf(hour, minute),
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'daily_practice_reminder',
          'Daily practice reminder',
          channelDescription:
              'A daily reminder to open Harmonica Coach and practise.',
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.inexact,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  Future<void> cancelReminder() async {
    await _ensureInitialised();
    await _plugin.cancel(id: _reminderNotificationId);
  }

  tz.TZDateTime _nextInstanceOf(int hour, int minute) {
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
    return scheduled;
  }
}
