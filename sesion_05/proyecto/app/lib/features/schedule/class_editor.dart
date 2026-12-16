import 'package:flutter/material.dart';

import 'class_session.dart';
import 'schedule_controller.dart';
import '../../core/app_theme.dart';

class ClassEditor extends StatefulWidget {
  final ScheduleController controller;
  final ClassSession? item;
  const ClassEditor({super.key, required this.controller, this.item});
  @override
  State<ClassEditor> createState() => _ClassEditorState();
}

class _ClassEditorState extends State<ClassEditor> {
  final form = GlobalKey<FormState>();
  late final TextEditingController subject, room, teacher;
  late int weekday;
  late TimeOfDay start, end;
  String? timeError;
  TimeOfDay parse(String time) {
    final p = time.split(':').map(int.parse).toList();
    return TimeOfDay(hour: p[0], minute: p[1]);
  }

  String time(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
  @override
  void initState() {
    super.initState();
    final i = widget.item;
    subject = TextEditingController(text: i?.subject);
    room = TextEditingController(text: i?.room);
    teacher = TextEditingController(text: i?.teacher);
    weekday = i?.weekday ?? widget.controller.day;
    start = parse(i?.start ?? '08:00');
    end = parse(i?.end ?? '09:00');
  }

  @override
  void dispose() {
    subject.dispose();
    room.dispose();
    teacher.dispose();
    super.dispose();
  }

  Future<void> pick(bool first) async {
    final t = await showTimePicker(
      context: context,
      initialTime: first ? start : end,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    if (t != null && mounted) {
      setState(() {
        if (first) {
          start = t;
        } else {
          end = t;
        }
        timeError = null;
      });
    }
  }

  Future<void> save() async {
    final valid = form.currentState!.validate();
    setState(
      () => timeError = ClassSession.validateHours(time(start), time(end)),
    );
    if (!valid || timeError != null) return;
    final item = ClassSession(
      id: widget.item?.id ?? 'local-${DateTime.now().microsecondsSinceEpoch}',
      subject: subject.text.trim(),
      weekday: weekday,
      start: time(start),
      end: time(end),
      room: room.text.trim(),
      teacher: teacher.text.trim(),
    );
    final success = await widget.controller.save(
      item,
      create: widget.item == null,
    );
    if (!mounted) return;
    if (success) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Clase guardada.')));
    } else {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.controller,
    builder: (context, _) => Scaffold(
      appBar: AppBar(
        title: Text(widget.item == null ? 'Nueva clase' : 'Editar clase'),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Form(
              key: form,
              child: ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  const Text(
                    'Dale un lugar en tu semana.',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -.5,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    widget.controller.demo
                        ? 'Los cambios del ejemplo viven solo en memoria.'
                        : 'Los cambios se sincronizan con tu horario personal.',
                    style: const TextStyle(color: CampusColors.muted),
                  ),
                  const SizedBox(height: 28),
                  if (widget.controller.error != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: Text(
                        widget.controller.error!,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ),
                  TextFormField(
                    controller: subject,
                    decoration: const InputDecoration(
                      labelText: 'Materia',
                      hintText: 'Ej. Cálculo diferencial',
                      prefixIcon: Icon(Icons.menu_book_outlined),
                    ),
                    maxLength: 120,
                    textCapitalization: TextCapitalization.sentences,
                    validator: (v) => v == null || v.trim().isEmpty
                        ? 'Escribe el nombre de la materia.'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: room,
                    decoration: const InputDecoration(
                      labelText: 'Aula',
                      hintText: 'Ej. 2-101',
                      prefixIcon: Icon(Icons.location_on_outlined),
                    ),
                    maxLength: 60,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: teacher,
                    decoration: const InputDecoration(
                      labelText: 'Docente (opcional)',
                      prefixIcon: Icon(Icons.person_outline),
                    ),
                    maxLength: 100,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<int>(
                    initialValue: weekday,
                    decoration: const InputDecoration(
                      labelText: 'Día de la semana',
                    ),
                    items: List.generate(
                      7,
                      (i) => DropdownMenuItem(
                        value: i + 1,
                        child: Text(dayNames[i]),
                      ),
                    ),
                    onChanged: (v) => setState(() => weekday = v!),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => pick(true),
                          icon: const Icon(Icons.schedule),
                          label: Text('Inicio  ${time(start)}'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => pick(false),
                          icon: const Icon(Icons.schedule),
                          label: Text('Fin  ${time(end)}'),
                        ),
                      ),
                    ],
                  ),
                  if (timeError != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Text(
                        timeError!,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ),
                  const SizedBox(height: 30),
                  FilledButton.icon(
                    onPressed: widget.controller.busy ? null : save,
                    icon: const Icon(Icons.check),
                    label: Text(
                      widget.controller.busy ? 'Guardando…' : 'Guardar clase',
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
