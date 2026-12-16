import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/app_theme.dart';
import 'class_session.dart';
import 'class_editor.dart';
import 'schedule_controller.dart';
import 'schedule_repository.dart';

class HomeScreen extends StatefulWidget {
  final ScheduleController controller;
  const HomeScreen({super.key, required this.controller});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  int tab = 0;
  final token = TextEditingController();
  ScheduleController get c => widget.controller;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    token.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && c.connected) c.refresh();
  }

  Future<void> portal() async {
    if (!await launchUrl(
          Uri.parse(portalUrl),
          mode: LaunchMode.externalApplication,
        ) &&
        mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo abrir el portal.')),
      );
    }
  }

  void edit([ClassSession? item]) {
    c.clearError();
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => ClassEditor(controller: c, item: item),
      ),
    );
  }

  Future<void> remove(ClassSession item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Eliminar esta clase?'),
        content: Text(
          '${item.subject} se eliminará del horario y sus recordatorios se actualizarán.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      final done = await c.remove(item);
      if (done && mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Clase eliminada.')));
      }
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: c,
    builder: (context, _) => Scaffold(
      appBar: AppBar(
        toolbarHeight: 76,
        title: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: CampusColors.green,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.calendar_month_outlined,
                color: Colors.white,
                size: 23,
              ),
            ),
            const SizedBox(width: 12),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Campus Agenda',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -.4,
                  ),
                ),
                Text(
                  'FIME · UANL',
                  style: TextStyle(
                    fontSize: 10,
                    letterSpacing: 2,
                    color: CampusColors.muted,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          if (c.repository != null && tab == 0)
            IconButton(
              tooltip: 'Actualizar horario',
              onPressed: c.busy ? null : c.refresh,
              icon: const Icon(Icons.sync),
            ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: !c.initialized
                ? const Center(child: CircularProgressIndicator())
                : Column(
                    children: [
                      if (c.busy) const LinearProgressIndicator(minHeight: 2),
                      if (c.error != null) message(c.error!, true),
                      if (c.notice != null) message(c.notice!, false),
                      Expanded(
                        child: tab == 2
                            ? connection()
                            : tab == 1
                            ? notifications()
                            : c.repository == null
                            ? welcome()
                            : schedule(),
                      ),
                    ],
                  ),
          ),
        ),
      ),
      floatingActionButton: tab == 0 && c.repository != null
          ? FloatingActionButton.extended(
              onPressed: c.busy ? null : () => edit(),
              backgroundColor: CampusColors.green,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add),
              label: const Text('Agregar clase'),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (v) => setState(() => tab = v),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            selectedIcon: Icon(Icons.calendar_month),
            label: 'Mi horario',
          ),
          NavigationDestination(
            icon: Icon(Icons.notifications_none),
            selectedIcon: Icon(Icons.notifications),
            label: 'Avisos',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Mi conexión',
          ),
        ],
      ),
    ),
  );
  Widget message(String text, bool error) => Container(
    margin: const EdgeInsets.fromLTRB(20, 4, 20, 6),
    padding: const EdgeInsets.fromLTRB(12, 6, 4, 6),
    decoration: BoxDecoration(
      color: error ? const Color(0xFFFFEEEA) : CampusColors.soft,
      borderRadius: BorderRadius.circular(10),
    ),
    child: Row(
      children: [
        Icon(
          error ? Icons.info_outline : Icons.check_circle_outline,
          size: 19,
          color: error ? const Color(0xFFA43D30) : CampusColors.green,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 12,
              color: error ? const Color(0xFF8C3328) : CampusColors.ink,
            ),
          ),
        ),
        IconButton(
          tooltip: 'Cerrar mensaje',
          icon: const Icon(Icons.close, size: 17),
          onPressed: () {
            if (error) {
              c.clearError();
            } else {
              setState(() => c.notice = null);
            }
          },
        ),
      ],
    ),
  );
  Widget welcome() => ListView(
    padding: const EdgeInsets.fromLTRB(24, 25, 24, 32),
    children: [
      const Text(
        'TU SEMANA, EN ORDEN',
        style: TextStyle(
          fontSize: 11,
          letterSpacing: 2,
          color: CampusColors.green,
          fontWeight: FontWeight.w700,
        ),
      ),
      const SizedBox(height: 18),
      const Text(
        'Un buen semestre\nempieza con un plan.',
        style: TextStyle(
          fontSize: 34,
          height: 1.15,
          fontWeight: FontWeight.w700,
          letterSpacing: -1.3,
        ),
      ),
      const SizedBox(height: 18),
      const Text(
        'Tus clases, tus horarios y un recordatorio para llegar con tiempo.',
        style: TextStyle(fontSize: 16, height: 1.6, color: CampusColors.muted),
      ),
      const SizedBox(height: 30),
      Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: CampusColors.green,
          borderRadius: BorderRadius.circular(22),
        ),
        child: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'ASÍ SE VERÁ TU DÍA',
              style: TextStyle(
                fontSize: 10,
                letterSpacing: 2,
                color: Color(0xFFC5DBCC),
              ),
            ),
            SizedBox(height: 16),
            Text(
              'Lunes',
              style: TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
            SizedBox(height: 24),
            Row(
              children: [
                Icon(Icons.menu_book_outlined, color: Colors.white),
                SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Cálculo diferencial',
                        style: TextStyle(
                          fontSize: 17,
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 7),
                      Text(
                        '08:00 – 09:30  ·  Aula 2-101',
                        style: TextStyle(
                          color: Color(0xFFD6E6DA),
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 22),
            Divider(color: Color(0xFF497C5F)),
            SizedBox(height: 12),
            Text(
              'Datos de ejemplo · Tu horario será personal',
              style: TextStyle(fontSize: 11, color: Color(0xFFD6E6DA)),
            ),
          ],
        ),
      ),
      const SizedBox(height: 30),
      FilledButton.icon(
        onPressed: () => setState(() => tab = 2),
        icon: const Icon(Icons.link),
        label: const Text('Conectar mi horario'),
      ),
      const SizedBox(height: 12),
      OutlinedButton(
        onPressed: c.busy ? null : c.explore,
        child: const Text('Explorar un ejemplo'),
      ),
      const SizedBox(height: 18),
      const Center(
        child: Text(
          'Demo del curso de desarrollo con Flutter',
          style: TextStyle(fontSize: 12, color: CampusColors.muted),
        ),
      ),
    ],
  );
  Widget schedule() {
    final items = c.visible;
    final total = items.fold<int>(0, (s, i) => s + i.duration);
    return RefreshIndicator(
      onRefresh: c.refresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(22, 20, 22, 110),
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Mi horario',
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -1,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: CampusColors.soft,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  c.demo ? 'EJEMPLO' : 'CONECTADO',
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1,
                    color: CampusColors.green,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          Text(
            c.demo
                ? 'Prueba libremente. Estos datos viven en memoria.'
                : 'Tu semana, a tu ritmo.',
            style: const TextStyle(color: CampusColors.muted, fontSize: 14),
          ),
          const SizedBox(height: 24),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: List.generate(7, (i) {
                final selected = c.day == i + 1;
                final count = c.schedule.classes
                    .where((s) => s.weekday == i + 1)
                    .length;
                return Padding(
                  padding: const EdgeInsets.only(right: 7),
                  child: Semantics(
                    selected: selected,
                    button: true,
                    label: '${dayNames[i]}, $count clases',
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () => c.selectDay(i + 1),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        width: 46,
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        decoration: BoxDecoration(
                          color: selected ? CampusColors.green : Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: selected
                                ? CampusColors.green
                                : CampusColors.line,
                          ),
                        ),
                        child: Column(
                          children: [
                            Text(
                              dayNames[i].substring(0, 3),
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: selected
                                    ? Colors.white
                                    : CampusColors.muted,
                              ),
                            ),
                            const SizedBox(height: 9),
                            Text(
                              '$count',
                              style: TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.w700,
                                color: selected
                                    ? Colors.white
                                    : CampusColors.ink,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
          const SizedBox(height: 26),
          if (items.isNotEmpty)
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: CampusColors.dark,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'TU ${dayNames[c.day - 1].toUpperCase()}',
                    style: const TextStyle(
                      color: Color(0xFFC8DDCE),
                      fontSize: 10,
                      letterSpacing: 2,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '${items.length} ${items.length == 1 ? 'clase' : 'clases'}, un día por aprovechar.',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      const Icon(
                        Icons.schedule,
                        color: Color(0xFFCCE1D2),
                        size: 17,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '${total ~/ 60} h${total % 60 == 0 ? '' : ' ${total % 60} min'} de clase  ·  Desde ${items.first.start}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFFCCE1D2),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          const SizedBox(height: 26),
          Row(
            children: [
              Text(
                dayNames[c.day - 1],
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              Text(
                '${items.length} ${items.length == 1 ? 'clase' : 'clases'}',
                style: const TextStyle(fontSize: 12, color: CampusColors.muted),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (items.isEmpty)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 46, horizontal: 20),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: CampusColors.line),
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Column(
                children: [
                  Icon(
                    Icons.wb_sunny_outlined,
                    size: 38,
                    color: CampusColors.green,
                  ),
                  SizedBox(height: 18),
                  Text(
                    'Un día con espacio para ti.',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                  ),
                  SizedBox(height: 9),
                  Text(
                    'Agrega una clase o disfruta tu tiempo libre.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: CampusColors.muted, height: 1.5),
                  ),
                ],
              ),
            ),
          ...items.map((item) => classTile(item)),
          const SizedBox(height: 10),
          Text(
            'Hora del horario: ${c.schedule.timezone}',
            style: const TextStyle(fontSize: 11, color: CampusColors.muted),
          ),
        ],
      ),
    );
  }

  Widget classTile(ClassSession item) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: CampusColors.line),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => edit(item),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 20, 8, 20),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 47,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.start,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      item.end,
                      style: const TextStyle(
                        fontSize: 12,
                        color: CampusColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 3,
                height: 46,
                margin: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: CampusColors.green,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.subject,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 9),
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on_outlined,
                          size: 14,
                          color: CampusColors.muted,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            item.room.isEmpty ? 'Aula por definir' : item.room,
                            style: const TextStyle(
                              fontSize: 12,
                              color: CampusColors.muted,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (item.teacher.isNotEmpty) ...[
                      const SizedBox(height: 5),
                      Text(
                        item.teacher,
                        style: const TextStyle(
                          fontSize: 11,
                          color: CampusColors.muted,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              PopupMenuButton<String>(
                tooltip: 'Opciones de ${item.subject}',
                padding: EdgeInsets.zero,
                onSelected: (v) => v == 'edit' ? edit(item) : remove(item),
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 'edit', child: Text('Editar')),
                  PopupMenuItem(value: 'delete', child: Text('Eliminar')),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );
  Widget connection() => ListView(
    padding: const EdgeInsets.all(24),
    children: [
      const Text(
        'Mi conexión',
        style: TextStyle(
          fontSize: 30,
          fontWeight: FontWeight.w700,
          letterSpacing: -1,
        ),
      ),
      const SizedBox(height: 10),
      const Text(
        'Tu horario, también en tu teléfono.',
        style: TextStyle(color: CampusColors.muted),
      ),
      const SizedBox(height: 28),
      if (c.connected) ...[
        panel(
          Icons.check_circle_outline,
          'Dispositivo vinculado',
          'Tus clases se guardan en tu horario personal. Actualiza para ver cambios hechos en el portal.',
        ),
        const SizedBox(height: 20),
        FilledButton.icon(
          onPressed: c.busy ? null : c.refresh,
          icon: const Icon(Icons.sync),
          label: const Text('Actualizar horario'),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: portal,
          icon: const Icon(Icons.open_in_new),
          label: const Text('Abrir mi portal'),
        ),
        const SizedBox(height: 28),
        TextButton.icon(
          onPressed: c.busy
              ? null
              : () async {
                  final yes = await showDialog<bool>(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('¿Desvincular dispositivo?'),
                      content: const Text(
                        'Se cancelarán los recordatorios y se borrará la clave de este teléfono. Tu horario seguirá en el portal.',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          child: const Text('Cancelar'),
                        ),
                        FilledButton(
                          onPressed: () => Navigator.pop(context, true),
                          child: const Text('Desvincular'),
                        ),
                      ],
                    ),
                  );
                  if (yes == true) await c.disconnect();
                },
          icon: const Icon(Icons.logout),
          label: const Text('Desvincular este dispositivo'),
        ),
      ] else ...[
        panel(
          Icons.phonelink_lock_outlined,
          'Un vínculo personal',
          'Inicia sesión en el portal, abre “Vincular Android” y copia tu clave. No compartas esa clave.',
        ),
        const SizedBox(height: 22),
        OutlinedButton.icon(
          onPressed: portal,
          icon: const Icon(Icons.open_in_new),
          label: const Text('1. Abrir portal y crear clave'),
        ),
        const SizedBox(height: 24),
        TextField(
          controller: token,
          obscureText: true,
          autocorrect: false,
          enableSuggestions: false,
          decoration: const InputDecoration(
            labelText: '2. Pega tu clave personal',
            hintText: 'Clave de 64 caracteres',
            prefixIcon: Icon(Icons.key_outlined),
          ),
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: c.busy
              ? null
              : () async {
                  if (await c.connect(token.text) && mounted) {
                    token.clear();
                    setState(() => tab = 0);
                  }
                },
          icon: const Icon(Icons.link),
          label: Text(c.busy ? 'Conectando…' : 'Conectar mi horario'),
        ),
        const SizedBox(height: 20),
        const Text(
          'La clave caduca en 30 días. Puedes revocarla o crear otra desde el portal.',
          style: TextStyle(
            fontSize: 12,
            color: CampusColors.muted,
            height: 1.5,
          ),
        ),
        if (c.demo)
          TextButton(
            onPressed: c.disconnect,
            child: const Text('Salir del ejemplo'),
          ),
      ],
      const SizedBox(height: 36),
      const Divider(),
      const SizedBox(height: 18),
      const Text(
        'Campus Agenda · Demo del curso',
        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
      ),
      const SizedBox(height: 8),
      const Text(
        'Paleta inspirada en FIME: verde, gris y blanco.',
        style: TextStyle(fontSize: 12, color: CampusColors.muted),
      ),
    ],
  );
  Widget notifications() => ListView(
    padding: const EdgeInsets.all(24),
    children: [
      const Text(
        'Con tiempo para llegar.',
        style: TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.w700,
          letterSpacing: -1,
        ),
      ),
      const SizedBox(height: 12),
      const Text(
        'Un recordatorio antes de cada clase, directo en tu Android.',
        style: TextStyle(color: CampusColors.muted, height: 1.5),
      ),
      const SizedBox(height: 26),
      if (!c.reminders.supported)
        panel(
          Icons.android,
          'Disponible en Android',
          'La vista web permite probar tu horario. Instala la app Android para recibir notificaciones locales.',
        ),
      if (!c.connected)
        Padding(
          padding: const EdgeInsets.only(top: 16),
          child: panel(
            Icons.link,
            'Conecta tu horario primero',
            'Los recordatorios usan las clases de tu cuenta. Vincula tu dispositivo en Mi conexión.',
          ),
        ),
      const SizedBox(height: 20),
      Container(
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: CampusColors.line),
          borderRadius: BorderRadius.circular(16),
        ),
        child: SwitchListTile.adaptive(
          value: c.enabled,
          onChanged: c.connected && c.reminders.supported && !c.busy
              ? c.setReminders
              : null,
          title: const Text(
            'Recordatorios de clases',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
          ),
          subtitle: Text(
            c.enabled
                ? 'Activados en este dispositivo'
                : 'Tú decides cuándo activarlos',
            style: const TextStyle(fontSize: 12),
          ),
        ),
      ),
      const SizedBox(height: 24),
      DropdownButtonFormField<int>(
        initialValue: c.lead,
        decoration: const InputDecoration(
          labelText: 'Avisarme antes de la clase',
        ),
        items: const [
          DropdownMenuItem(value: 5, child: Text('5 minutos antes')),
          DropdownMenuItem(value: 10, child: Text('10 minutos antes')),
          DropdownMenuItem(value: 15, child: Text('15 minutos antes')),
          DropdownMenuItem(value: 30, child: Text('30 minutos antes')),
        ],
        onChanged: c.busy ? null : (v) => c.changeLead(v!),
      ),
      const SizedBox(height: 22),
      if (c.enabled)
        Text(
          '${c.pending} recordatorios pendientes',
          style: const TextStyle(
            color: CampusColors.green,
            fontWeight: FontWeight.w600,
          ),
        ),
      const SizedBox(height: 10),
      OutlinedButton.icon(
        onPressed: c.connected && c.reminders.supported && !c.busy
            ? () => c.testNotification()
            : null,
        icon: const Icon(Icons.notifications_active_outlined),
        label: const Text('Enviar prueba ahora'),
      ),
      const SizedBox(height: 12),
      OutlinedButton.icon(
        onPressed: c.connected && c.reminders.supported && !c.busy
            ? () => c.testNotification(scheduled: true)
            : null,
        icon: const Icon(Icons.alarm_add_outlined),
        label: const Text('Programar prueba en 1 minuto'),
      ),
      const SizedBox(height: 26),
      panel(
        Icons.info_outline,
        'Un pequeño detalle',
        'Android puede retrasar los avisos. Si cambias tu horario en el portal, abre o actualiza la app para renovar los recordatorios. Desactívalos al terminar el semestre.',
      ),
    ],
  );
  Widget panel(IconData icon, String title, String text) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: CampusColors.soft,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: CampusColors.green, size: 28),
        const SizedBox(height: 14),
        Text(
          title,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        Text(
          text,
          style: const TextStyle(
            fontSize: 13,
            height: 1.6,
            color: CampusColors.muted,
          ),
        ),
      ],
    ),
  );
}
