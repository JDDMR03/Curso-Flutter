import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/app_theme.dart';
import 'features/schedule/schedule_controller.dart';
import 'features/schedule/home_screen.dart';
import 'features/notifications/reminder_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final controller = ScheduleController(reminders: ReminderService());
  runApp(CampusApp(controller: controller));
  controller.initialize();
}

class CampusApp extends StatelessWidget {
  final ScheduleController controller;
  const CampusApp({super.key, required this.controller});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Campus Agenda',
    debugShowCheckedModeBanner: false,
    theme: campusTheme(),
    locale: const Locale('es', 'MX'),
    supportedLocales: const [Locale('es', 'MX')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    home: HomeScreen(controller: controller),
  );
}
