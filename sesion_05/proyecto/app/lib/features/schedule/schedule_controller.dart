import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'class_session.dart';
import 'schedule_repository.dart';
import '../notifications/reminder_service.dart';

class ScheduleController extends ChangeNotifier {
  final FlutterSecureStorage storage;
  final ReminderService reminders;
  ScheduleRepository? repository;
  Schedule schedule = const Schedule();
  bool busy = false, initialized = false, demo = false, enabled = false;
  int day = DateTime.now().weekday, lead = 10, pending = 0;
  String? error, notice;
  ScheduleController({
    required this.reminders,
    this.storage = const FlutterSecureStorage(),
  });
  bool get connected => repository != null && !demo;
  List<ClassSession> get visible =>
      schedule.classes.where((c) => c.weekday == day).toList()
        ..sort((a, b) => a.start.compareTo(b.start));
  Future<void> initialize() async {
    try {
      await reminders.initialize();
      final token = await storage.read(key: 'campus.token');
      enabled = await storage.read(key: 'campus.reminders') == 'true';
      lead = int.tryParse(await storage.read(key: 'campus.lead') ?? '10') ?? 10;
      if (token != null) {
        repository = ApiScheduleRepository(token);
        await refresh();
      }
    } catch (_) {
      error =
          'No se pudo restaurar la conexión. Vuelve a vincular tu dispositivo.';
    }
    initialized = true;
    notifyListeners();
  }

  void selectDay(int value) {
    day = value;
    notifyListeners();
  }

  void clearError() {
    error = null;
    notifyListeners();
  }

  Future<void> explore() async {
    if (busy) return;
    repository?.close();
    repository = MemoryScheduleRepository();
    demo = true;
    enabled = false;
    day = 1;
    await refresh();
  }

  Future<bool> connect(String token) async {
    if (busy) return false;
    if (!RegExp(r'^[a-f0-9]{64}$').hasMatch(token.trim())) {
      error = 'Pega la clave de 64 caracteres que aparece en el portal.';
      notifyListeners();
      return false;
    }
    busy = true;
    error = null;
    notifyListeners();
    final candidate = ApiScheduleRepository(token.trim());
    try {
      final data = await candidate.load();
      await reminders.clear();
      await storage.write(key: 'campus.token', value: token.trim());
      await storage.write(key: 'campus.reminders', value: 'false');
      repository?.close();
      repository = candidate;
      schedule = data;
      demo = false;
      enabled = false;
      pending = 0;
      notice = 'Tu horario está conectado.';
      return true;
    } catch (e) {
      candidate.close();
      error = e.toString();
      return false;
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  Future<void> refresh() async {
    if (busy || repository == null) return;
    busy = true;
    error = null;
    notifyListeners();
    try {
      schedule = await repository!.load();
      await _syncReminders();
    } catch (e) {
      error = e.toString();
      if (e is ApiException && e.status == 401) {
        await reminders.clear();
        enabled = false;
        pending = 0;
        schedule = const Schedule();
        await storage.delete(key: 'campus.token');
        await storage.delete(key: 'campus.reminders');
        repository?.close();
        repository = null;
      }
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  Future<void> _syncReminders() async {
    if (enabled && connected) {
      try {
        pending = await reminders.reconcile(schedule, lead);
        if (!await reminders.permitted()) {
          enabled = false;
          await storage.write(key: 'campus.reminders', value: 'false');
          notice =
              'Android no permite notificaciones. Puedes activarlas en Avisos.';
        }
      } catch (_) {
        notice = 'El horario se guardó, pero los avisos no pudieron actualizarse. Reintenta desde Avisos.';
      }
    }
  }

  Future<bool> save(ClassSession item, {bool create = false}) async {
    if (busy || repository == null) return false;
    busy = true;
    error = null;
    notifyListeners();
    try {
      await repository!.save(item, schedule.revision, create: create);
      day = item.weekday;
      try {
        schedule = await repository!.load();
        await _syncReminders();
      } catch (_) {
        await reminders.clear();
        pending = 0;
        notice = 'La clase se guardó. Actualiza el horario para verla y renovar los avisos.';
      }
      return true;
    } catch (e) {
      error = e.toString();
      return false;
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  Future<bool> remove(ClassSession item) async {
    if (busy || repository == null) return false;
    busy = true;
    error = null;
    notifyListeners();
    try {
      await repository!.remove(item.id, schedule.revision);
      schedule = Schedule(
        classes: schedule.classes.where((c) => c.id != item.id).toList(),
        revision: schedule.revision + 1,
        timezone: schedule.timezone,
      );
      await _syncReminders();
      return true;
    } catch (e) {
      error = e.toString();
      return false;
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  Future<void> setReminders(bool value) async {
    if (busy || !connected) return;
    busy = true;
    error = null;
    notifyListeners();
    try {
      if (value && !await reminders.requestPermission()) {
        error = reminders.supported
            ? 'No se concedió el permiso. Puedes seguir usando tu horario.'
            : 'Los avisos locales se prueban en la app Android.';
        return;
      }
      enabled = value;
      await storage.write(key: 'campus.reminders', value: '$value');
      if (value) {
        await _syncReminders();
      } else {
        await reminders.clear();
        pending = 0;
      }
    } catch (_) {
      error = 'No se pudieron configurar los recordatorios.';
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  Future<void> changeLead(int value) async {
    if (busy) return;
    busy = true;
    notifyListeners();
    try {
      lead = value;
      await storage.write(key: 'campus.lead', value: '$value');
      await _syncReminders();
    } catch (_) {
      error = 'No se pudo guardar la anticipación. Intenta otra vez.';
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  Future<void> testNotification({bool scheduled = false}) async {
    try {
      if (scheduled) {
        await reminders.testScheduled();
        notice = 'Prueba programada para dentro de un minuto. Android puede retrasarla.';
      } else {
        await reminders.testNow();
        notice = 'Notificación de prueba enviada.';
      }
      pending = await reminders.pending();
    } catch (e) {
      error = e.toString().replaceFirst('Exception: ', '');
    }
    notifyListeners();
  }

  Future<void> disconnect() async {
    if (busy) return;
    busy = true;
    notifyListeners();
    try {
      if (connected) await repository?.revoke();
    } catch (_) {
      notice = 'Desvinculado aquí. Sin conexión, revoca también la clave desde el portal.';
    }
    await reminders.clear();
    await storage.delete(key: 'campus.token');
    await storage.delete(key: 'campus.reminders');
    repository?.close();
    repository = null;
    schedule = const Schedule();
    demo = false;
    enabled = false;
    pending = 0;
    busy = false;
    error = null;
    notifyListeners();
  }

  @override
  void dispose() {
    repository?.close();
    super.dispose();
  }
}
