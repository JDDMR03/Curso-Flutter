import 'package:flutter/material.dart';

import '../models/clase.dart';

class TarjetaClase extends StatelessWidget {
  const TarjetaClase({super.key, required this.clase});
  final Clase clase;
  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(clase.materia, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Row(
              children: [
                Text('${clase.inicio} - ${clase.fin}'),
                const SizedBox(width: 16),
                Text(clase.aula),
                const SizedBox(width: 16),
                Text(clase.maestro),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
