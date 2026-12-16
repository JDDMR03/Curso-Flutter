import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../schedule/class_session.dart';

// Pure function so midnight and week-boundary behavior can be tested without Android.
tz.TZDateTime nextReminder(
  ClassSession item,
  tz.TZDateTime now,
  int leadMinutes,
) {
  final parts = item.start.split(':').map(int.parse).toList();
  var days = (item.weekday - now.weekday + 7) % 7;
  var occurrence = tz.TZDateTime(
    now.location,
    now.year,
    now.month,
    now.day + days,
    parts[0],
    parts[1],
  );
  var reminder = occurrence.subtract(Duration(minutes: leadMinutes));
  if (!reminder.isAfter(now)) {
    days += 7;
    occurrence = tz.TZDateTime(
      now.location,
      now.year,
      now.month,
      now.day + days,
      parts[0],
      parts[1],
    );
    reminder = occurrence.subtract(Duration(minutes: leadMinutes));
  }
  return reminder;
}

class ReminderService {
  final plugin = FlutterLocalNotificationsPlugin();
  bool ready = false;
  bool get supported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
  static const details = NotificationDetails(
    android: AndroidNotificationDetails(
      'campus_classes_v1',
      'Próximas clases',
      channelDescription: 'Recordatorios de tu horario universitario',
      importance: Importance.high,
      priority: Priority.high,
      icon: 'ic_notification',
    ),
  );
  Future<void> initialize() async {
    tzdata.initializeTimeZones();
    if (!supported) return;
    await plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_notification'),
      ),
    );
    ready = true;
  }

  Future<bool> requestPermission() async {
    if (!supported || !ready) return false;
    return await plugin
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >()
            ?.requestNotificationsPermission() ??
        false;
  }

  Future<bool> permitted() async =>
      supported &&
      ready &&
      (await plugin
              .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin
              >()
              ?.areNotificationsEnabled() ??
          false);
  Future<void> clear() async {
    if (supported && ready) await plugin.cancelAll();
  }

  Future<int> reconcile(Schedule schedule, int lead) async {
    if (!supported || !ready || !await permitted()) return 0;
    final zone = tz.getLocation(schedule.timezone);
    final now = tz.TZDateTime.now(zone);
    // Cancel/rebuild the complete small schedule: no orphaned or duplicate alarms.
    await clear();
    final sorted = List<ClassSession>.of(schedule.classes)
      ..sort((a, b) => a.id.compareTo(b.id));
    for (var index = 0; index < sorted.length; index++) {
      final item = sorted[index];
      await plugin.zonedSchedule(
        id: index + 1,
        title: 'Tu clase está por comenzar',
        body:
            '${item.subject} · ${item.start}${item.room.isEmpty ? '' : ' · ${item.room}'}',
        scheduledDate: nextReminder(item, now, lead),
        notificationDetails: details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
        payload: item.id,
      );
    }
    return sorted.length;
  }

  Future<void> testNow() async {
    if (!await requestPermission()) {
      throw Exception('Activa el permiso de notificaciones en Android.');
    }
    await plugin.show(
      id: 1001,
      title: 'Todo listo, Campus Agenda',
      body: 'Así recibirás los recordatorios de tus clases.',
      notificationDetails: details,
    );
  }

  Future<void> testScheduled() async {
    if (!await requestPermission()) {
      throw Exception('Activa el permiso de notificaciones en Android.');
    }
    await plugin.zonedSchedule(
      id: 1002,
      title: 'Tu recordatorio de prueba',
      body: 'La programación local está funcionando.',
      scheduledDate: tz.TZDateTime.now(tz.getLocation('America/Monterrey'))
          .add(const Duration(minutes: 1)),
      notificationDetails: details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  Future<int> pending() async => supported && ready
      ? (await plugin.pendingNotificationRequests()).length
      : 0;
}
