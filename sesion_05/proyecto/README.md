# Campus Agenda · Demo completa

Proyecto final del curso Flutter. Interfaz en español con verde `#195B3C`, verde oscuro `#123E2D`, gris `#A7AAAD` y blanco, inspirados en la referencia de FIME.

Portal publicado: https://campus-agenda-fime.dios-morenor.chatgpt.site

## Estructura

- `app/`: app Flutter para Android, con vista web para revisión visual.
- `backend/`: portal, API y almacenamiento D1 de ChatGPT Sites.
- `evidencias/`: capturas de la demo.
- `CampusAgenda-demo.apk`: instalador Android de la demo (depuración).

## Probar con tu propio horario

1. Abre el portal e inicia sesión con ChatGPT.
2. Agrega clases manualmente o descarga e importa el JSON de ejemplo. La importación pide confirmar el reemplazo.
3. En el portal, abre **Vincular Android** y crea una clave personal.
4. En la app, abre **Mi conexión**, pega la clave y pulsa **Conectar mi horario**.
5. Consulta días, agrega, edita o elimina una clase. Actualizar sincroniza cambios del portal.
6. En Android, abre **Avisos**, concede permiso y activa recordatorios. Usa **Enviar prueba ahora** o **Programar prueba en 1 minuto** para comprobarlos.

La clave dura 30 días. Generar una nueva invalida la anterior. No la compartas ni la agregues al código. La app la almacena usando `flutter_secure_storage`. El servidor almacena únicamente su SHA-256. Desvincular cancela los avisos locales y revoca el token cuando hay conexión; si la red falla, revócalo también desde el portal.

Para instalar sin compilar, copia `CampusAgenda-demo.apk` a tu teléfono Android (7.0 o posterior), ábrelo y permite la instalación desde esa fuente cuando Android lo solicite. Después de instalar puedes retirar ese permiso. El APK utiliza el portal publicado de forma predeterminada.

**Explorar un ejemplo** funciona sin cuenta con datos en memoria. No simula una conexión real, y no activa los recordatorios personales.

## Recorrido para presentar la demo (10 minutos)

1. **Minutos 0–2:** abre el ejemplo en Android; cambia entre lunes y sábado para mostrar la lista y el estado vacío.
2. **Minutos 2–4:** inicia sesión en el portal e importa `backend/public/horario-ejemplo.json`. Crea la clave personal y vincula Android sin proyectar ni compartir la clave.
3. **Minutos 4–6:** agrega una clase desde Android y actualiza el portal. Edita el aula en el portal y actualiza Android para mostrar el recorrido completo de los datos.
4. **Minutos 6–8:** activa los avisos, envía la prueba inmediata y programa la prueba de un minuto. Explica que Android puede retrasar la entrega programada.
5. **Minutos 8–10:** muestra la separación entre widgets, controlador, repositorio HTTP y servicio de avisos. Elimina la clase de prueba y desactiva los recordatorios al terminar.

Para demostrar privacidad con dos alumnos, cada uno debe iniciar sesión con su propia cuenta y generar su propia clave. No utilices una clave común para el grupo.

## Ejecutar Flutter

Desde `app/`:

```sh
flutter pub get
flutter run
flutter analyze
flutter test
flutter build apk --debug
```

El SDK utilizado es Flutter 3.47.1 / Dart 3.13.1. Mantener `pubspec.lock`. La configuración Android usa Java 17 o superior, compileSdk 37, minSdk 24 y desugaring. El APK es de demostración, firmado con la clave de depuración; no es una publicación de tienda.

La URL publicada está en `schedule_repository.dart` como valor predeterminado de `API_URL`. Puede sustituirse al compilar mediante `--dart-define=API_URL=https://...`. No se incluyen claves de servicio ni tokens de alumnos en el APK.

## API

Rutas bajo `/api/v1`:

- `GET /health`: estado público.
- `GET /me/schedule`: horario propio, zona y revisión.
- `PUT /me/schedule`: importación atómica, requiere `revision` actual.
- `GET /me/classes`: clases propias.
- `POST /me/classes`: crea una clase con `revision` actual.
- `GET/PATCH/DELETE /me/classes/{id}`: acceso únicamente al propietario. PATCH recibe `revision`; DELETE usa `?revision=N`.
- `POST/DELETE /me/devices`: crear o revocar el vínculo desde la sesión web.
- `DELETE /me/device`: revocar el token del dispositivo actual.

Las solicitudes móviles usan `Authorization: Bearer <clave-personal>`. El propietario se deriva de una credencial validada; el cuerpo no puede elegir otro usuario. Sin identidad se responde 401; un id ajeno devuelve 404. Una revisión desactualizada devuelve 409 y requiere actualizar. Las escrituras no se reintentan automáticamente.

Máximo 100 clases y archivo JSON de 100 KB; materias de hasta 120 caracteres; días de 1 (lunes) a 7 (domingo); horas HH:mm; inicio anterior a fin. Solapamientos permitidos. Un horario semanal por usuario, sin fechas de semestre.

## Backend local

Desde `backend/`, instalar dependencias con el helper de Sites usado en la creación, o `npm run install:ci`. `npm run dev -- --port 5276` inicia el portal. El helper `scripts/vite/local-auth.ts` simula identidad únicamente en desarrollo y loopback; no se publica como autenticación alternativa. Las tablas se crean mediante las migraciones `drizzle/`, nunca desde una solicitud.

Pruebas del contrato: `node tests/api.test.mjs`. Utilizan SQLite en memoria y dos identidades ficticias. La base de desarrollo y la publicada son independientes.

## Notificaciones y límites

- Avisos locales Android, no push. La vista web no solicita notificaciones.
- Recurrencia semanal calculada con la zona IANA del horario. Anticipación de 5, 10, 15 o 30 minutos.
- Al refrescar o modificar, se cancelan los avisos anteriores y se reconstruye la lista completa; no quedan duplicados.
- Android puede retrasar alarmas inexactas, incluida la prueba de un minuto. La prueba inmediata verifica permiso y canal, pero no sustituye la prueba programada.
- Cambios del portal llegan a los avisos al abrir o actualizar la app. No hay sincronización en segundo plano ni edición offline.
- La configuración incluye receptores de reinicio. Forzar detención del sistema puede impedir la entrega hasta volver a abrir.
- Desactivar avisos al terminar el semestre: el MVP no interpreta vacaciones ni calendario académico.

## Relación con las sesiones

1. Widgets y tarjetas: `class_session.dart`, tema y lista.
2. Estado y formulario: `class_editor.dart`, selector de día.
3. Modularidad: controlador, contrato y repositorio de memoria.
4. API: repositorio HTTP, portal, identidad y D1.
5. Avisos: `reminder_service.dart`, permisos y reconciliación.

Esta carpeta es la demo final de la sesión 5. Las versiones recortadas para las sesiones previas se prepararán a partir de ella.

## Validación de la entrega

- `flutter analyze`: sin incidencias.
- `flutter test`: siete pruebas aprobadas: horarios, cambio de semana y horario de verano, formulario móvil, guardado seguido de fallo de red y conflicto de revisión.
- `node tests/api.test.mjs`: tres grupos aprobados, con separación entre usuarios, validación de importaciones, revisiones y rotación/revocación de claves.
- APK compilado e instalado en emulador Android API 37; pantalla de horario inspeccionada y capturada en `evidencias/android-horario.png`.
- Desde Android, la API publicada rechazó una clave inválida con HTTP 401. El diagnóstico nativo creó ocho recordatorios semanales, los redujo a dos, los canceló y verificó la notificación inmediata.
- La notificación programada de prueba también se entregó con la app en segundo plano, confirmada por Android como id `1002`; la inmediata usó id `1001`.
- El flujo autenticado de importación y edición se comprobó con identidades ficticias en desarrollo. La vinculación de una cuenta real en el portal publicado requiere iniciar sesión y seguir el recorrido indicado arriba; no se incluyeron credenciales personales en las pruebas ni en los archivos.

`app/test_driver/notification_smoke.dart` es un diagnóstico opcional para emulador. No es la entrada del APK entregado: la app normal inicia desde `lib/main.dart`.
