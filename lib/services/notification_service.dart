import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tzdata;

class NotificationService {
  static final _notifications =
      FlutterLocalNotificationsPlugin();

  static bool isEnabled = true;

  static Future<void> init() async {
    tzdata.initializeTimeZones();

    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const initSettings =
        InitializationSettings(android: androidSettings);

    await _notifications.initialize(initSettings);
  }

  static Future<void> scheduleDeadline({
    required int id,
    required String title,
    required DateTime date,
  }) async {
    if (!isEnabled) return;

    final scheduledDate =
        tz.TZDateTime.from(date, tz.local)
            .subtract(const Duration(hours: 8));

    await _notifications.zonedSchedule(
      id,
      'Deadline Hari Ini',
      title,
      scheduledDate,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'deadline_channel',
          'Deadline Tugas',
          importance: Importance.max,
          priority: Priority.high,
        ),
      ),
      androidScheduleMode:
          AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents:
          DateTimeComponents.dateAndTime,
    );
  }

  static Future<void> scheduleHMinusOne({
    required int id,
    required String title,
    required DateTime date,
  }) async {
    if (!isEnabled) return;

    final hMinusOne = date.subtract(const Duration(days: 1));
    if (hMinusOne.isBefore(DateTime.now())) return;

    final scheduledDate =
        tz.TZDateTime.from(hMinusOne, tz.local)
            .subtract(const Duration(hours: 8));

    await _notifications.zonedSchedule(
      id + 1,
      'Deadline Besok',
      title,
      scheduledDate,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'deadline_channel',
          'Deadline Tugas',
          importance: Importance.max,
          priority: Priority.high,
        ),
      ),
      androidScheduleMode:
          AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  static Future<void> cancel(int id) async {
    await _notifications.cancel(id);
    await _notifications.cancel(id + 1);
  }

  static Future<void> setEnabled(bool value) async {
    isEnabled = value;
  }
}
