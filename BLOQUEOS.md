# BLOQUEOS — S.O.S.PY

## B-2026-12-21-01 — Fuente de pantalla de perfil ciudadano

- **Estado:** RESUELTO COMO DISPONIBILIDAD DE FUENTE; implementación recuperada y publicada en la rama de integración.
- **Fuente verificada:** `panic_button_flutter-master.zip`, 1.508.489 bytes; SHA-256 `321bef363328dd346e78c6b03fd933692ea2f98108f7311918a92c9b45c96f76`.
- **Integridad:** `unzip -t` PASS; 282 entradas.
- **Archivo original:** `panic_button_flutter-master/lib/screens/profile_screen.dart`; 16.893 bytes.
- **Implementación y prueba:** `mobile/panic_button_flutter-master/lib/screens/profile_screen.dart` y `test/screens/profile_screen_test.dart`, publicadas en la rama.
- **Salvaguardas:** consentimiento médico desactivado por defecto; conserva datos existentes del perfil; no envía rutas locales de imagen a Firestore; no almacena CI ni contraseña para biometría.
- **Validación pendiente:** Flutter/Dart SDK no disponible; tests añadidos, todavía no ejecutados.

## B-2026-12-21-02 — Validación Flutter/Dart no ejecutable

- **Estado:** ABIERTO.
- **Comprobación:** `flutter` y `dart` no están disponibles localmente.
- **Acción requerida:** ejecutar `flutter test`, `flutter analyze` y builds Android/iOS en runner Flutter.
- **Regla:** no declarar PASS ni compilación exitosa sin resultados reales.

## B-2026-12-21-03 — Dependencias de PanicHomeScreen ausentes en la rama de integración

- **Estado:** ABIERTO — bloquea la integración segura de `panic_home_screen.dart`.
- **Fuente:** `panic_button_flutter-master.zip`, SHA-256 verificado `321bef363328dd346e78c6b03fd933692ea2f98108f7311918a92c9b45c96f76`.
- **Comprobación:** la pantalla original importa módulos que no existen en la rama actual. GitHub respondió NOT_FOUND para:
  - `lib/screens/emergency_active_screen.dart`
  - `lib/screens/history_screen.dart`
  - `lib/widgets/status_card.dart`
  - `lib/widgets/command_center_drawer.dart`
  - `lib/widgets/security_pin_modal.dart`
- **Dependencias transitivas también ausentes:** `history_detail_screen.dart`, `contacts_screen.dart`, `tracking_settings_screen.dart`, `settings_screen.dart`, `permission_settings_screen.dart`.
- **Riesgo:** publicar únicamente `panic_home_screen.dart` dejaría imports rotos; copiar todas las versiones del ZIP sin conciliar los contratos de servicios podría revertir correcciones recientes de seguridad/outbox.
- **Decisión:** NO publicar una pantalla parcial ni copiar carpetas completas. Primero reconciliar cada dependencia con los servicios actuales y restaurar el conjunto mínimo coherente, con pruebas.
- **Próximo paso:** mapear los imports/APIs de las dependencias del ZIP contra la rama y recuperar en una iteración el primer módulo dependiente que pueda compilarse de forma aislada.
