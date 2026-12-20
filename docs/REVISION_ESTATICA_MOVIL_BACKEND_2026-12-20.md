# Revisión estática adicional de aplicaciones y contrato policial — 2026-12-20

## Alcance y límites
Revisión de fuentes del paquete integrado en `mobile/panic_button_flutter-master`, `mobile/police_response_app` y backend `dashboard/emergency-dashboard-master/server.js`. No se ejecutó Flutter/Dart ni se compilaron APK/IPA: el entorno de trabajo no dispone del SDK Flutter/Dart ni de Xcode. Los hallazgos siguientes son inspección de código y configuración, no pruebas en dispositivos.

## Hallazgos priorizados

### P0 — App policial iOS no está lista para compilar ni operar
- El proyecto `mobile/police_response_app` no contiene todavía directorios nativos completos `android/` ni `ios/`; existe un script de bootstrap, pero no fue ejecutado por falta de Flutter SDK.
- La pantalla de patrullaje rechaza explícitamente el seguimiento cuando la plataforma no es Android.
- El callback iOS `policeTrackingIosBackground` únicamente inicializa bindings y devuelve `true`; no obtiene ni transmite ubicación.
- Por tanto, el requisito de app policial Android+iOS no está satisfecho. El scaffold generado tampoco bastará por sí solo: se debe diseñar y probar una implementación iOS compatible con Core Location y los límites de ejecución en segundo plano de Apple.

### P0 — Configuración Firebase de app policial pendiente
- `main.dart` de la app policial llama a `Firebase.initializeApp()` sin `DefaultFirebaseOptions`.
- No se encontró configuración nativa Firebase de esa app dentro del paquete candidato (archivos `google-services.json` / `GoogleService-Info.plist` fueron excluidos o no están presentes).
- Sin un proyecto Firebase institucional autorizado y sus archivos de configuración por plataforma/ambiente, Auth, FCM y la conexión Socket.IO autenticada no pueden validarse ni se debe asumir que arrancarán.
- Acción: crear/confirmar proyecto Firebase controlado por S.O.S.PY o la institución, registrar los identificadores Android/iOS definitivos y configurar credenciales fuera del repositorio público.

### P0 — Permisos iOS de ubicación de la app ciudadana incompletos
- El `ios/Runner/Info.plist` ciudadano contiene textos de uso de cámara y micrófono, pero no se observan `NSLocationWhenInUseUsageDescription`, `NSLocationAlwaysAndWhenInUseUsageDescription` ni `UIBackgroundModes` con ubicación.
- La app incluye funciones de ubicación y seguimiento; en iOS esto puede impedir solicitar permisos o mantener la función prevista.
- Acción: definir los textos de propósito, el nivel real de acceso requerido y las capacidades iOS justificadas; después probar permisos, suspensión, reinicio y consumo en dispositivos. No declarar seguimiento continuo garantizado: iOS lo limita según API, permisos y estado del sistema.

### P1 — Seguimiento policial Android: controles y validación pendiente
- El servicio usa notificación persistente, exige permiso `LocationPermission.always`, transmite a HTTPS y se detiene ante respuestas 401/403. Es una base razonable para seguimiento visible y autorizado.
- La obtención de ubicación usa `AndroidSettings`; la UI actualmente restringe el seguimiento a Android, coherente con la implementación incompleta de iOS.
- El script de bootstrap inserta el servicio `id.flutter.flutter_background_service.BackgroundService` y permisos de foreground location. Debe verificarse contra la versión efectiva del plugin y el manifiesto generado, además de las exigencias de Android 13/14+.
- Acción: compilar con versiones fijadas, inspeccionar merged manifest y probar en dispositivos reales con pantalla apagada, ahorro de batería, pérdida de red, revocación de permiso, cierre de sesión y reinicio.

### P1 — Cola offline de acciones: base implementada, idempotencia desigual
- `PoliceOutbox` guarda acciones en almacenamiento seguro, conserva FIFO ante fallos de red y reemplaza ubicaciones antiguas por la última posición.
- El backend valida `clientEventId` para confirmación de recepción y transición de estado; la ruta de transición lo pasa a la capa de datos. Esto permite deduplicación si la capa de datos la aplica correctamente.
- El endpoint de ubicación no usa un identificador idempotente, lo que es aceptable para posiciones reemplazables, pero no debe tratarse como historial fiable de cada intento.
- Acción: agregar pruebas de reintento duplicado, cambio de usuario, rechazo 400/404/409 y recuperación de conectividad; verificar la unicidad/idempotencia real en la capa DB.

### P1 — Contrato app policial ↔ backend coincide en rutas principales
Se encontraron implementadas en backend las rutas consumidas por la app:
- `GET /api/police/mobile/me`
- `GET /api/police/mobile/assignments`
- `POST /api/police/mobile/assignments/:id/ack`
- `PATCH /api/police/mobile/assignments/:id/status`
- `POST /api/police/mobile/location`
- `POST /api/police/mobile/device-token`

Las rutas principales exigen `requirePoliceAgent`; la app envía token Firebase como Bearer. La ruta de ubicación normaliza y valida coordenadas antes de persistirlas y emitir actualización. Esto confirma alineación nominal de endpoints, no una prueba E2E de autenticación, permisos, datos o tiempo real.

### P2 — Identidad visual iOS ciudadano
- El `CFBundleDisplayName` todavía figura como “Panic Button Flutter”, mientras Android usa “S.O.S.PY Ciudadano”.
- Acción: normalizar nombre visible, bundle identifiers y versiones antes de distribución; no cambiar IDs hasta confirmar titularidad y configuración Firebase/Apple.

## Estado de esta pasada
- Revisadas fuentes de seguimiento, cola offline, rutas backend y manifiesto/plist ciudadano.
- Contratos principales de la app policial coinciden con las rutas del backend.
- No se modificó código de aplicación ni se generaron binarios.
- No se ejecutaron pruebas en dispositivos ni compilación.
- `main` y producción permanecen intactos.

## Próximos pasos técnicos
1. Resolver titularidad y configuración Firebase institucional de ambas apps.
2. Generar scaffold nativo policial con una versión fijada de Flutter, revisar manifiestos y registrar los cambios.
3. Completar permisos/capacidades iOS ciudadano y diseñar seguimiento policial iOS con Core Location.
4. Ejecutar `flutter pub get`, `flutter analyze`, pruebas y builds Android; compilar iOS en macOS con Xcode.
5. Preparar entorno de pruebas y ejecutar circuito ciudadano → 911 → asignación → unidad → ubicación → evidencia, con cuentas y datos ficticios.
