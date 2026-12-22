# Curso Flutter · Campus Agenda

Material y proyecto del curso de desarrollo Android con Flutter: cinco sesiones de dos horas.

## Estructura

- `reto_1/`: proyecto que se irá completando durante las sesiones.
- `docs/`: guías generales e instalación del entorno.
- `sesion_01/` a `sesion_05/`: presentaciones y guías de cada sesión.
- `sesion_05/proyecto/app/`: demo final de referencia.

El backend de ChatGPT Sites mantiene un repositorio independiente y se excluye de este repositorio. Los APK, las dependencias descargadas y los archivos generados también se excluyen.

## Ejecutar el proyecto del curso

Con Flutter, el SDK Android y un dispositivo preparados:

```sh
git clone https://github.com/JDDMR03/Curso-Flutter.git
cd Curso-Flutter/reto_1
flutter pub get
flutter run
```

## Guardar el avance de cada sesión

Desde la raíz de `Curso-Flutter`, agrega las carpetas que modificaste. Por ejemplo, al terminar la sesión 2:

```sh
git status
git add reto_1 sesion_02
git diff --cached --stat
git commit -m "Sesión 2: filtro por día y formulario"
git push
```

Usa un commit descriptivo por avance para poder consultar las versiones anteriores. Conserva `pubspec.lock` y utiliza la versión de Flutter acordada para el curso.

## Recorrido

1. Introducción, widgets y tarjetas de clases.
2. Estado, filtro por día y formularios con validación.
3. Separación en módulos, controlador y repositorio en memoria.
4. API y horarios por usuario.
5. Notificaciones locales Android.
