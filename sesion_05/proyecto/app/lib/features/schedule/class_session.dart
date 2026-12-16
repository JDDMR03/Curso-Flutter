class ClassSession {
  final String id, subject, room, teacher, start, end;
  final int weekday;
  const ClassSession({
    required this.id,
    required this.subject,
    required this.weekday,
    required this.start,
    required this.end,
    this.room = '',
    this.teacher = '',
  });
  factory ClassSession.fromJson(Map<String, dynamic> j) => ClassSession(
    id: j['id'] as String,
    subject: j['subject'] as String,
    weekday: j['weekday'] as int,
    start: j['start'] as String,
    end: j['end'] as String,
    room: j['room'] as String? ?? '',
    teacher: j['teacher'] as String? ?? '',
  );
  Map<String, dynamic> toJson() => {
    'subject': subject,
    'weekday': weekday,
    'start': start,
    'end': end,
    'room': room,
    'teacher': teacher,
  };
  int get duration => minutes(end) - minutes(start);
  static int minutes(String value) {
    final parts = value.split(':');
    return int.parse(parts[0]) * 60 + int.parse(parts[1]);
  }

  static String? validateHours(String start, String end) {
    final pattern = RegExp(r'^(?:[01]\d|2[0-3]):[0-5]\d$');
    if (!pattern.hasMatch(start) || !pattern.hasMatch(end)) {
      return 'Selecciona horas válidas.';
    }
    return minutes(start) >= minutes(end)
        ? 'El fin debe ser posterior al inicio.'
        : null;
  }
}

const dayNames = [
  'Lunes',
  'Martes',
  'Miércoles',
  'Jueves',
  'Viernes',
  'Sábado',
  'Domingo',
];
const demoClasses = [
  ClassSession(
    id: 'demo-1',
    subject: 'Cálculo diferencial',
    weekday: 1,
    start: '08:00',
    end: '09:30',
    room: '2-101',
    teacher: 'Dra. Laura Martínez',
  ),
  ClassSession(
    id: 'demo-2',
    subject: 'Programación orientada a objetos',
    weekday: 1,
    start: '10:00',
    end: '12:00',
    room: 'Lab. 3',
    teacher: 'Ing. Carlos Ruiz',
  ),
  ClassSession(
    id: 'demo-3',
    subject: 'Física I',
    weekday: 1,
    start: '13:00',
    end: '14:30',
    room: '3-204',
    teacher: 'Dr. Miguel Flores',
  ),
  ClassSession(
    id: 'demo-4',
    subject: 'Álgebra lineal',
    weekday: 2,
    start: '09:00',
    end: '10:30',
    room: '2-103',
    teacher: 'Dra. Ana López',
  ),
  ClassSession(
    id: 'demo-5',
    subject: 'Cálculo diferencial',
    weekday: 3,
    start: '08:00',
    end: '09:30',
    room: '2-101',
    teacher: 'Dra. Laura Martínez',
  ),
  ClassSession(
    id: 'demo-6',
    subject: 'Programación orientada a objetos',
    weekday: 3,
    start: '10:00',
    end: '12:00',
    room: 'Lab. 3',
    teacher: 'Ing. Carlos Ruiz',
  ),
  ClassSession(
    id: 'demo-7',
    subject: 'Álgebra lineal',
    weekday: 4,
    start: '09:00',
    end: '10:30',
    room: '2-103',
    teacher: 'Dra. Ana López',
  ),
  ClassSession(
    id: 'demo-8',
    subject: 'Física I',
    weekday: 5,
    start: '13:00',
    end: '14:30',
    room: '3-204',
    teacher: 'Dr. Miguel Flores',
  ),
];

class Schedule {
  final List<ClassSession> classes;
  final int revision;
  final String timezone;
  const Schedule({
    this.classes = const [],
    this.revision = 0,
    this.timezone = 'America/Monterrey',
  });
  factory Schedule.fromJson(Map<String, dynamic> j) => Schedule(
    classes: (j['classes'] as List)
        .map((c) => ClassSession.fromJson(c as Map<String, dynamic>))
        .toList(),
    revision: j['revision'] as int,
    timezone: j['timezone'] as String,
  );
}
