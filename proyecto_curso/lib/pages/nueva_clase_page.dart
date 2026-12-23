import 'package:flutter/material.dart';

import '../models/clase.dart';
import '../utils/horas.dart';

class NuevaClasePage extends StatefulWidget {
  const NuevaClasePage({super.key, required this.diaInicial});
  final int diaInicial;
  @override
  State<NuevaClasePage> createState() => _NuevaClasePageState();
}

class _NuevaClasePageState extends State<NuevaClasePage> {
  final _formKey = GlobalKey<FormState>();
  final _materia = TextEditingController();
  final _aula = TextEditingController();
  final _maestro = TextEditingController();
  final _inicio = TextEditingController(text: '08:00');
  final _fin = TextEditingController(text: '09:00');
  late int _dia;
  @override
  void initState() {
    super.initState();
    _dia = widget.diaInicial;
  }

  @override
  void dispose() {
    _materia.dispose();
    _aula.dispose();
    _inicio.dispose();
    _fin.dispose();
    super.dispose();
  }

  String? _validarHora(String? valor) {
    return horaAMinutos(valor ?? '') == null
        ? 'Usa HH:mm, por ejemplo 08:30.'
        : null;
  }

  String? _validarFin(String? valor) {
    final formato = _validarHora(valor);
    if (formato != null) return formato;
    final inicio = horaAMinutos(_inicio.text);
    final fin = horaAMinutos(valor!);
    if (inicio != null && fin! <= inicio) {
      return 'Termina después de la hora de inicio.';
    }
    return null;
  }

  void _guardar() {
    if (!_formKey.currentState!.validate()) return;
    final nueva = Clase(
      materia: _materia.text.trim(),
      inicio: _inicio.text.trim(),
      fin: _fin.text.trim(),
      aula: _aula.text.trim(),
      dia: _dia,
      maestro: _maestro.text.trim(),
    );
    Navigator.pop(context, nueva);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nueva clase')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              TextFormField(
                controller: _materia,
                decoration: const InputDecoration(labelText: 'Materia'),
                validator: (valor) => (valor == null || valor.trim().isEmpty)
                    ? 'Escribe la materia.'
                    : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _aula,
                decoration: const InputDecoration(labelText: 'Aula (opcional)'),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<int>(
                initialValue: _dia,
                decoration: const InputDecoration(
                  labelText: 'Día de la semana',
                ),
                items: List.generate(
                  7,
                  (i) => DropdownMenuItem(
                    value: i + 1,
                    child: Text(diasSemana[i]),
                  ),
                ),
                onChanged: (valor) {
                  if (valor != null) _dia = valor;
                },
                validator: (valor) => valor == null || valor < 1 || valor > 7
                    ? 'Elige un día entre 1 y 7.'
                    : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _inicio,
                keyboardType: TextInputType.datetime,
                decoration: const InputDecoration(labelText: 'Inicio (HH:mm)'),
                validator: _validarHora,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _fin,
                keyboardType: TextInputType.datetime,
                decoration: const InputDecoration(labelText: 'Fin (HH:mm)'),
                validator: _validarFin,
              ),
              TextFormField(
                controller: _maestro,
                decoration: const InputDecoration(labelText: 'Maestro'),
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _guardar,
                child: const Text('Guardar clase'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
