import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:campus_agenda/main.dart';
import 'package:campus_agenda/features/schedule/schedule_controller.dart';
import 'package:campus_agenda/features/notifications/reminder_service.dart';

void main() {
  testWidgets('Mobile demo filters empty days and validates class form', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final controller = ScheduleController(reminders: ReminderService())
      ..initialized = true;
    await controller.explore();
    await tester.pumpWidget(CampusApp(controller: controller));
    await tester.pumpAndSettle();
    expect(find.text('Cálculo diferencial'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('Sáb'));
    await tester.pumpAndSettle();
    expect(find.text('Un día con espacio para ti.'), findsOneWidget);
    await tester.tap(find.text('Agregar clase'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Guardar clase'));
    await tester.tap(find.text('Guardar clase'));
    await tester.pumpAndSettle();
    expect(find.text('Escribe el nombre de la materia.'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).first, 'Materia nueva');
    await tester.ensureVisible(find.text('Guardar clase'));
    await tester.tap(find.text('Guardar clase'));
    await tester.pumpAndSettle();
    expect(find.text('Materia nueva'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
