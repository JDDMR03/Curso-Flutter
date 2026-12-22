# Curso Flutter · Proyecto Curso

Material y proyecto del curso de desarrollo Android con Flutter: cinco sesiones de dos horas.

## Estructura

- `proyecto_curso/`: app donde se integran todos los retos de las sesiones.
- `docs/`: guía de instalación del entorno.
- `sesion_01/` a `sesion_05/`: presentaciones de cada sesión.
- `sesion_05/proyecto/app/`: demo final de referencia.

Las guías del instructor se conservan localmente y se excluyen de GitHub. El backend de ChatGPT Sites mantiene un repositorio independiente. Los APK, las dependencias descargadas y los archivos generados también se excluyen.

## Ejecutar el proyecto del curso

Con Flutter, el SDK Android y un dispositivo preparados:

```sh
git clone https://github.com/JDDMR03/Curso-Flutter.git
cd Curso-Flutter/proyecto_curso
flutter pub get
flutter run
```

## Guardar el avance de cada sesión

Los cambios de cada sesión se integran en `proyecto_curso/`. Al terminar una sesión, actualiza `version` en `proyecto_curso/pubspec.yaml` y crea un commit y una etiqueta con esa versión.

Ejemplo para cuando se complete la sesión 2: cambia la versión a `0.2.0+2` y, desde la raíz de `Curso-Flutter`, ejecuta:

```sh
git status
git add proyecto_curso sesion_02
git diff --cached --stat
git commit -m "v0.2.0: sesión 2, filtro y formulario"
git tag -a v0.2.0 -m "Sesión 2: estado y formularios"
git push origin main --follow-tags
```

Conserva `pubspec.lock` y utiliza la versión de Flutter acordada para el curso. Las etiquetas se crean al terminar el avance y permiten volver al código de esa sesión.

## Versiones

| Versión | Avance |
| --- | --- |
| `v0.1.0` | Base de interfaz de la sesión 1; app renombrada a Proyecto Curso. |

Versiones previstas: `v0.2.0` para estado y formularios, `v0.3.0` para módulos, `v0.4.0` para API y `v0.5.0` para avisos. Se crearán cuando se complete cada etapa.

Para practicar desde la primera versión en una rama nueva:

```sh
git fetch --tags
git switch -c practica-sesion-1 v0.1.0
```

## Recorrido

1. Introducción, widgets y tarjetas de clases.
2. Estado, filtro por día y formularios con validación.
3. Separación en módulos, controlador y repositorio en memoria.
4. API y horarios por usuario.
5. Notificaciones locales Android.
