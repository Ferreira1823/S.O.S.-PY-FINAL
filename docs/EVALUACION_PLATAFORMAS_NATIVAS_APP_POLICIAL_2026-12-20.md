# Evaluación de plataformas nativas — app policial S.O.S.PY — 20/12/2026

## Inspección directa del paquete candidato

Ruta examinada: `mobile/police_response_app`.

Hallazgo:
- Existen `lib/main.dart`, `lib/police_background_tracking.dart`, `lib/police_outbox.dart`, `pubspec.yaml`, fragmentos de permisos/manifiesto Android y un recurso drawable.
- **No existen** directorios completos `android/` ni `ios/` en la app policial.
- La app ciudadana sí incluye árboles nativos `android/` e `ios/`, con Gradle Kotlin DSL, proyecto Xcode, AppDelegate e Info.plist.
- El script `scripts/bootstrap-police-platforms.sh` pretende generar ambos árboles con `flutter create`, luego insertar permisos y configuración.

## Revisión del bootstrap existente

El script es una base útil, pero no debe ejecutarse sin revisión y posterior compilación:
1. Registra un servicio Android con clase `id.flutter.flutter_background_service.BackgroundService`; se debe confirmar que el nombre/clase y los metadatos coincidan con la versión efectiva del plugin y con el manifiesto generado por Flutter.
2. Declara permisos de ubicación en segundo plano y servicio foreground. La solicitud de permisos en runtime, la notificación visible, el flujo de autorización y las restricciones por versión Android deben comprobarse en dispositivo.
3. Añade modos iOS `location` y `remote-notification`, pero eso no garantiza ejecución continua ni que Apple autorice el caso de uso. Requiere implementación y pruebas con Core Location, APNs, capacidades y política aplicable.
4. El script no establece identificadores institucionales definitivos, perfiles de firma ni configuración Firebase por ambiente.
5. El script no comprueba que el resultado final compile ni ejecuta tests.

## Bloqueo de inicialización Firebase

La app policial invoca `Firebase.initializeApp()` sin opciones explícitas. Como el paquete candidato excluye la configuración Firebase, la inicialización sólo funcionará si los archivos nativos de configuración se instalan correctamente por ambiente o si se incorpora una configuración explícita segura. No se deben inventar IDs ni reutilizar el proyecto Firebase de terceros.

## Herramientas disponibles en este entorno

- Java: disponible.
- Flutter SDK: no disponible.
- Dart SDK: no disponible.
- Gradle CLI: no disponible.
- Xcode/macOS: no disponible (entorno Linux).

Por tanto no es posible ejecutar honestamente `flutter create`, `flutter pub get`, `flutter analyze`, `flutter test`, `flutter build apk` ni `flutter build ios` aquí.

## Decisión

No se generaron carpetas nativas manuales ni se copió un scaffold inventado. La opción segura es ejecutar el bootstrap con Flutter SDK compatible, revisar los manifiestos generados y validar cada permiso y servicio contra el plugin instalado; luego compilar Android en Linux/macOS y iOS en macOS.

## Próximos pasos

1. Disponer Flutter SDK compatible con Dart `^3.11.1`.
2. Ejecutar el bootstrap en una copia limpia de la rama de integración.
3. Revisar AndroidManifest, Gradle, Info.plist, AppDelegate y capacidades Xcode.
4. Definir IDs institucionales y configuración Firebase/APNs autorizada.
5. Ejecutar análisis, pruebas y builds de depuración; validar en teléfonos reales.
6. Probar ubicación foreground/background con consentimiento, notificación visible, ahorro de batería y pérdida de conectividad.
