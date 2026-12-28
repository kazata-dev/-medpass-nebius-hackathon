import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class AlarmService {
  static final AlarmService instance = AlarmService._init();
  final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  AlarmService._init();

  Future<void> init() async {
    tz.initializeTimeZones();
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initSettings = InitializationSettings(
      android: androidSettings,
    );

    await _notificationsPlugin.initialize(initSettings);

    // Minta kebenaran notifikasi & exact alarm pada Android 13/14+
    final androidImplementation =
        _notificationsPlugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    await androidImplementation?.requestNotificationsPermission();
    await androidImplementation?.requestExactAlarmsPermission();
  }

  /// Jadualkan penggera harian berulang pada waktu spesifik (cth: '08:00')
  Future<void> scheduleDailyMedicationAlarm({
    required int alarmId,
    required String title,
    required String body,
    required String timeHHMM,
  }) async {
    final parts = timeHHMM.split(':');
    final int hour = int.parse(parts[0]);
    final int minute = int.parse(parts[1]);

    final now = tz.TZDateTime.now(tz.local);
    var scheduledDate =
        tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
      'medpass_urgent_alarms',
      'Peringatan Ubat Penting',
      channelDescription: 'Penggera waktu pengambilan ubat pesakit',
      importance: Importance.max,
      priority: Priority.high,
      fullScreenIntent: true,
      enableVibration: true,
    );

    await _notificationsPlugin.zonedSchedule(
      alarmId,
      title,
      body,
      scheduledDate,
      const NotificationDetails(android: androidDetails),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  /// Jadualkan tunda (Snooze) 15 minit dari sekarang
  Future<void> scheduleSnoozeAlarm({
    required int alarmId,
    required String title,
    required String body,
    int minutes = 15,
  }) async {
    final scheduledDate =
        tz.TZDateTime.now(tz.local).add(Duration(minutes: minutes));

    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
      'medpass_urgent_alarms',
      'Peringatan Ubat Penting',
      importance: Importance.max,
      priority: Priority.high,
      fullScreenIntent: true,
    );

    await _notificationsPlugin.zonedSchedule(
      alarmId + 99999,
      '⏰ Tunda: $title',
      body,
      scheduledDate,
      const NotificationDetails(android: androidDetails),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  Future<void> cancelAlarm(int alarmId) async {
    await _notificationsPlugin.cancel(alarmId);
  }
}
