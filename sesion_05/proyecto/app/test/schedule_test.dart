import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;
import 'package:campus_agenda/features/schedule/class_session.dart';
import 'package:campus_agenda/features/notifications/reminder_service.dart';

void main() {
  setUpAll(tzdata.initializeTimeZones);
  test('validates ranges and rejects malformed hours', () {
    expect(ClassSession.validateHours('08:00', '09:30'), isNull);
    expect(ClassSession.validateHours('08:00', '08:00'), isNotNull);
    expect(ClassSession.validateHours('23:00', '01:00'), isNotNull);
    expect(ClassSession.validateHours('25:00', '26:00'), isNotNull);
  });
  test('Monday 00:05 reminder falls on Sunday', () {
    final zone = tz.getLocation('America/Monterrey');
    final now = tz.TZDateTime(zone, 2026, 12, 13, 20);
    const item = ClassSession(
      id: '1',
      subject: 'Prueba',
      weekday: 1,
      start: '00:05',
      end: '01:00',
    );
    final result = nextReminder(item, now, 10);
    expect(result, tz.TZDateTime(zone, 2026, 12, 13, 23, 55));
  });
  test('passed reminder advances a week even before class starts', () {
    final zone = tz.getLocation('America/Monterrey');
    final now = tz.TZDateTime(zone, 2026, 12, 14, 7, 55);
    const item = ClassSession(
      id: '1',
      subject: 'Prueba',
      weekday: 1,
      start: '08:00',
      end: '09:00',
    );
    expect(
      nextReminder(item, now, 10),
      tz.TZDateTime(zone, 2026, 12, 21, 7, 50),
    );
  });
  test('DST next week keeps local class time', () {
    final zone = tz.getLocation('America/New_York');
    final now = tz.TZDateTime(zone, 2026, 3, 2, 9);
    const item = ClassSession(
      id: '1',
      subject: 'Prueba',
      weekday: 1,
      start: '08:00',
      end: '09:00',
    );
    final result = nextReminder(item, now, 10);
    expect(result, tz.TZDateTime(zone, 2026, 3, 9, 7, 50));
    expect(result.timeZoneOffset, const Duration(hours: -4));
  });
}
