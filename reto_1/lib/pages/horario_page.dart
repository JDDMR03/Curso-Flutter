import 'package:flutter/material.dart';

import '../models/clase.dart';
import '../widgets/tarjeta_clase.dart';

const _clases = <Clase>[
  Clase(
    materia: 'Cálculo diferencial',
    inicio: '08:00',
    fin: '09:30',
    aula: 'A-201',
    dia: 1,
  ),
  Clase(
    materia: 'Programación I',
    inicio: '09:30',
    fin: '11:00',
    aula: 'B-101',
    dia: 1,
  ),
  Clase(
    materia: 'Física I',
    inicio: '11:00',
    fin: '12:30',
    aula: 'C-301',
    dia: 1,
  ),
];

class HorarioPage extends StatelessWidget {
  const HorarioPage({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mi horario')),
      body: SafeArea(
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text('Clases de ejemplo'),
            ),
            Expanded(
              child: Align(
                alignment: Alignment.topCenter,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TarjetaClase(clase: _clases.first),
                    TarjetaClase(clase: _clases.last),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
