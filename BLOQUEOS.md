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

- **Estado:** ABIERTO — bloquea la integración de `panic_home_screen.dart`.
- **Fuente:** `panic_button_flutter-master.zip`, SHA-256 verificado `321bef363328dd346e78c6b03fd933692ea2f98108f7311918a92c9b45c96f76`.
- **Comprobación actual:** `StatusCard` fue restaurado de forma autónoma y ya no depende de la pantalla de permisos ausente. Siguen faltando en la rama:
  - `lib/screens/emergency_active_screen.dart`
  - `lib/screens/history_screen.dart`
  - `lib/widgets/command_center_drawer.dart`
  - `lib/widgets/security_pin_modal.dart`
  - `lib/screens/permission_settings_screen.dart` y otras pantallas transitivas.
- **Riesgo:** publicar únicamente PanicHomeScreen dejaría imports no resueltos; copiar versiones antiguas sin conciliar servicios podría revertir correcciones de seguridad/outbox.
- **Decisión:** restaurar dependencias de una en una, verificando contratos actuales. No copiar carpetas completas.

## B-2026-12-21-04 — PIN de seguridad heredado con valor predeterminado débil

- **Estado:** ABIERTO — bloquea la restauración directa de `SecurityPinModal`.
- **Comprobación en ZIP:** el modal compara el PIN ingresado con `StorageService.securityCode`; el servicio heredado usa `1234` como valor predeterminado si no hay PIN configurado.
- **Riesgo:** una instalación sin PIN configurado podría permitir desactivar la emergencia con un código público y predecible.
- **Acción requerida:** definir un flujo seguro de configuración/recuperación de PIN y evitar fallback débil antes de integrar el modal.
