// Native Android smoke harness. Not the shipped app entry point.
import 'package:flutter/material.dart';
import 'package:campus_agenda/features/notifications/reminder_service.dart';
import 'package:campus_agenda/features/schedule/class_session.dart';
import 'package:campus_agenda/features/schedule/schedule_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    const MaterialApp(
      home: Scaffold(
        body: Center(child: Text('Campus Agenda · verificación de avisos')),
      ),
    ),
  );
  final service = ReminderService();
  await service.initialize();
  await Future<void>.delayed(const Duration(seconds: 3));
  try {
    final api = ApiScheduleRepository('0' * 64);
    try {
      await api.load();
      throw StateError('The published API accepted an invalid credential.');
    } on ApiException catch (e) {
      if (e.status != 401) rethrow;
      debugPrint(
        'CAMPUS_API_PASS: Android reached the published API; invalid credential rejected with 401.',
      );
    } finally {
      api.close();
    }
    if (!await service.permitted()) {
      throw StateError(
        'Grant notification permission to the test package before running.',
      );
    }
    await service.reconcile(const Schedule(classes: demoClasses), 10);
    if (await service.pending() != 8) {
      throw StateError('Expected eight weekly reminders.');
    }
    await service.reconcile(
      Schedule(classes: demoClasses.take(2).toList()),
      15,
    );
    if (await service.pending() != 2) {
      throw StateError('Reconciliation left stale alarms.');
    }
    await service.clear();
    if (await service.pending() != 0) throw StateError('Cancellation failed.');
    await service.testNow();
    await service.testScheduled();
    debugPrint(
      'CAMPUS_NATIVE_PASS: eight alarms, edit/reconcile to two, cancel all, immediate notification and timed test requested.',
    );
  } catch (e) {
    debugPrint('CAMPUS_NATIVE_FAIL: $e');
  }
}
