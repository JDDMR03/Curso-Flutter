import 'package:flutter/material.dart';
import 'package:proyecto_curso/pages/nueva_clase_page.dart';

import '../models/clase.dart';
import '../utils/horas.dart';
import '../widgets/tarjeta_clase.dart';

const _iniciales = <Clase>[
  Clase(
    materia: 'Cálculo diferencial',
    inicio: '08:00',
    fin: '09:30',
    aula: 'A-201',
    dia: 1,
    maestro: 'Dr. Pérez',
  ),
  Clase(
    materia: 'Programación I',
    inicio: '09:30',
    fin: '11:00',
    aula: 'B-101',
    dia: 1,
    maestro: 'Dr. Pérez',
  ),
  Clase(
    materia: 'Física I',
    inicio: '11:00',
    fin: '12:30',
    aula: 'C-301',
    dia: 2,
    maestro: 'Dr. Pérez',
  ),
];

class HorarioPage extends StatefulWidget {
  const HorarioPage({super.key});
  @override
  State<HorarioPage> createState() => _HorarioPageState();
}

class _HorarioPageState extends State<HorarioPage> {
  final _clases = List<Clase>.of(_iniciales);
  int _diaSeleccionado = 1;
  void agregarClase(Clase clase) {
    setState(() {
      _clases.add(clase);
      _diaSeleccionado = clase.dia;
    });
  }

  Future<void> _abrirFormulario() async {
    final nueva = await Navigator.push<Clase>(
      context,
      MaterialPageRoute<Clase>(
        builder: (_) => NuevaClasePage(diaInicial: _diaSeleccionado),
      ),
    );
    if (!mounted || nueva == null) return;
    agregarClase(nueva);
  }

  @override
  Widget build(BuildContext context) {
    final visibles = _clases.where((c) => c.dia == _diaSeleccionado).toList()
      ..sort(
        (a, b) => horaAMinutos(a.inicio)!.compareTo(horaAMinutos(b.inicio)!),
      );
    return Scaffold(
      appBar: AppBar(title: const Text('Mi horario')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _abrirFormulario,
        icon: const Icon(Icons.add),
        label: const Text('Agregar clase'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: List.generate(7, (i) {
                  final dia = i + 1;
                  return ChoiceChip(
                    label: Text(diasSemana[i].substring(0, 3)),
                    selected: _diaSeleccionado == dia,
                    onSelected: (seleccionado) {
                      if (seleccionado) {
                        setState(() => _diaSeleccionado = dia);
                      }
                    },
                  );
                }),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                '${diasSemana[_diaSeleccionado - 1]} · '
                '${visibles.length} clases',
              ),
            ),
            Expanded(
              child: visibles.isEmpty
                  ? const Center(child: Text('No tienes clases este día'))
                  : ListView.builder(
                      padding: const EdgeInsets.only(bottom: 100),
                      itemCount: visibles.length,
                      itemBuilder: (context, index) =>
                          TarjetaClase(clase: visibles[index]),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
