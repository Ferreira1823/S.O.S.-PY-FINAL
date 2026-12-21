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

## B-2026-12-21-04 — Implementación de PIN de seis dígitos no recuperada

- **Estado:** ABIERTO — bloqueo crítico de seguridad; impide integrar `SecurityPinModal` y `EmergencyActiveScreen`.
- **Declaración histórica:** `docs/FASE5B_AVANCE_COMPONENTE_APP_CIUDADANA.md` informa PIN obligatorio de seis dígitos, migración a `flutter_secure_storage` y actualización de PIN heredados.
- **Auditoría de fuentes:** se inspeccionaron el ZIP Flutter original, `DOC-20261220-WA0021.zip` (SHA-256 `e494314b13767517561d65090e03a114146a8fc09c69e2b0c1243f1cbbb86dfc`), los tres ZIP V4 (SHA-256 documentados en el informe de auditoría), y los ZIP de parche V3/21-12 disponibles en Library. Los ZIP DOC y V4 pasan `ZipFile.testzip()` sin errores.
- **Resultado del código:** en DOC y los tres V4, `pubspec.yaml` no declara `flutter_secure_storage`; `StorageService` guarda PIN en SharedPreferences y devuelve `1234` por defecto; `SecurityCodeScreen` valida cuatro dígitos; `SecurityPinModal` limita entrada a cuatro. Los hashes de ambos widgets/pantallas y de `pubspec.yaml` coinciden entre DOC y V4. V4 actualiza otros métodos de `StorageService`, pero no implementa PIN de seis dígitos ni secure storage. Los parches V3/21-12 tampoco contienen ese flujo.
- **GitHub:** rama activa sin dependencia ni pantallas; las búsquedas de código, ramas y PRs no localizaron la implementación alternativa.
- **Riesgo:** integrar el modal de la fuente recuperada mantiene PIN de cuatro dígitos y fallback público; habilitar cierre SOS con ese contrato es inseguro.
- **Decisión:** no copiar el código antiguo ni inventar una implementación distinta y presentarla como recuperada. Se detiene esta línea hasta disponer del commit/paquete que realmente contenga el código de seis dígitos y almacenamiento seguro. Si no aparece esa fuente, habrá que aprobar explícitamente una reconstrucción nueva como tarea distinta, con dependencia verificada, migración y pruebas.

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
