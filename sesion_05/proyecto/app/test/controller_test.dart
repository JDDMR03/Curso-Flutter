import 'package:flutter_test/flutter_test.dart';
import 'package:campus_agenda/features/notifications/reminder_service.dart';
import 'package:campus_agenda/features/schedule/class_session.dart';
import 'package:campus_agenda/features/schedule/schedule_controller.dart';
import 'package:campus_agenda/features/schedule/schedule_repository.dart';

class RecordingReminders extends ReminderService {
  bool cleared = false;
  @override
  Future<void> clear() async => cleared = true;
}

class InterruptedRepository extends MemoryScheduleRepository {
  bool rejectWrite = false;
  int writes = 0;
  @override
  Future<Schedule> load() async => throw const ApiException(0, 'Sin conexión');
  @override
  Future<void> save(ClassSession item, int rev, {bool create = false}) async {
    writes++;
    if (rejectWrite) throw const ApiException(409, 'Actualiza el horario');
    await super.save(item, rev, create: create);
  }
}

void main() {
  test(
    'A confirmed write stays successful when the following refresh fails',
    () async {
      final reminders = RecordingReminders();
      final repository = InterruptedRepository();
      final controller = ScheduleController(reminders: reminders)
        ..repository = repository
        ..pending = 8;
      addTearDown(controller.dispose);

      expect(await controller.save(demoClasses.first), isTrue);
      expect(repository.writes, 1);
      expect(controller.error, isNull);
      expect(controller.notice, contains('La clase se guardó'));
      expect(controller.busy, isFalse);
      expect(reminders.cleared, isTrue);
      expect(controller.pending, 0);
    },
  );

  test('A stale revision reports failure without retrying the write', () async {
    final reminders = RecordingReminders();
    final repository = InterruptedRepository()..rejectWrite = true;
    final controller = ScheduleController(reminders: reminders)
      ..repository = repository;
    addTearDown(controller.dispose);

    expect(await controller.save(demoClasses.first), isFalse);
    expect(repository.writes, 1);
    expect(controller.error, 'Actualiza el horario');
    expect(controller.busy, isFalse);
    expect(reminders.cleared, isFalse);
  });
}
