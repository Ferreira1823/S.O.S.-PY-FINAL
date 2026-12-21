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
  - `lib/widgets/command_center_drawer.dart`
  - `lib/widgets/security_pin_modal.dart`
  - otras pantallas transitivas todavía no conciliadas.
- **Riesgo:** publicar únicamente PanicHomeScreen dejaría imports no resueltos; copiar versiones antiguas sin conciliar servicios podría revertir correcciones de seguridad/outbox.
- **Decisión:** restaurar dependencias de una en una, verificando contratos actuales. No copiar carpetas completas.

## B-2026-12-21-04 — Política de contraseña/PIN de cierre no conciliada

- **Estado:** ABIERTO — bloquea la restauración de `SecurityPinModal` y la integración de `EmergencyActiveScreen`.
- **Evidencia documental localizada:** `docs/FASE5B_AVANCE_COMPONENTE_APP_CIUDADANA.md` (19/12/2026) afirma que se implementó PIN obligatorio de seis dígitos con `flutter_secure_storage`, migración desde SharedPreferences y actualización de PIN heredado. Es una declaración de avance, no el código de implementación.
- **Árbol de la rama activa:** `pubspec.yaml` no declara `flutter_secure_storage`; `StorageService` usa SharedPreferences para `security_code` y conserva fallback `'1234'`; no existen `SecurityCodeScreen` ni `SecurityPinModal`.
- **Búsqueda ampliada:** revisadas todas las siete ramas del repositorio y los archivos/parches de PR #1 y #2. No aparece una rama adicional de PIN ni un cambio de implementación de seis dígitos. La búsqueda de código solo devuelve el informe documental. El ZIP fuente disponible contiene validación de cuatro dígitos.
- **Riesgo:** activar el cierre con el estado actual permitiría el fallback público; copiar el modal del ZIP mantendría el PIN de cuatro dígitos. Añadir ahora una dependencia/API sin una fuente verificable incumpliría la conciliación solicitada.
- **Decisión:** bloqueo permanece abierto. No integrar modal ni pantalla activa hasta recuperar la implementación verificable o definir y validar el contrato completo de almacenamiento seguro, alta/cambio, migración de instalaciones existentes y tests. No inventar un mecanismo de recuperación ni considerar el informe documental como evidencia de código.

## B-2026-12-21-05 — servidor principal del dashboard ausente y fuente ZIP insegura

- **Estado:** ABIERTO — bloquea el arranque verificable del backend/dashboard integrado.
- **GitHub:** la rama activa contiene políticas auxiliares de autenticación/autorización, evidencias, flujo policial y pruebas, pero no contiene `dashboard/emergency-dashboard-master/server.js` ni `database.js`.
- **ZIP dashboard:** contiene ambos archivos, pero la copia de `server.js` no es importable de forma segura: habilita CORS `*`, permite conexiones Socket.IO a namespaces sin autenticación visible y no contiene verificación Firebase ID token / middleware de autorización en sus rutas.
- **Validación de fuente:** `node --check server.js` PASS (solo sintaxis); esto no acredita seguridad ni integración funcional.
- **Decisión:** no copiar el servidor heredado ni su base SQLite de demostración. Hay que reconstruir/adaptar el entrypoint para usar las políticas actuales y contratos de datos existentes, con pruebas HTTP/Socket.IO de autenticación, propiedad UID y roles antes de habilitarlo.

## Conciliación de PR — 21/12/2026

- PR #1 y PR #2 forman la secuencia base de integración; no son trabajos duplicados.
- PR #3 y PR #4 son aportes documentales separados.
- La corrección de reintentos por titular de PR #5 ya se aplicó a la rama activa (`canPromptEvidenceForUser`, conservación de pendientes y revalidación tras renovar token).
- PR #5 permanece abierta en borrador; no fusionar su rama original sin revisar el diff actualizado.
- Ninguna PR fue fusionada y `main` permanece intacta.


 
## B-2026-12-21-06 — Validación de seguimiento GPS pendiente de Flutter SDK

- **Estado:** ABIERTO solo para validación de ejecución.
- **Implementación:** `TrackingSettingsScreen` restaurada y publicada en la rama de integración; sus imports y firmas se contrastaron con `LocationService`, `ConnectivityService`, `HomeController` y dependencias declaradas.
- **Limitación:** no se puede ejecutar `flutter analyze`, pruebas widget ni build Android/iOS porque el entorno no tiene Flutter/Dart SDK.
- **Acción requerida:** ejecutar esas validaciones en un runner Flutter antes de considerar el módulo apto para piloto.
