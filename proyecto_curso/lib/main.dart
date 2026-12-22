import 'package:flutter/material.dart';

import 'pages/horario_page.dart';

void main() => runApp(const AgendaApp());

class AgendaApp extends StatelessWidget {
  const AgendaApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Proyecto Curso',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF195B3C)),
      ),
      home: const HorarioPage(),
    );
  }
}
