# PLAN DE CONTINUIDAD — S.O.S.PY

**Corte:** 21/12/2026  
**Objetivo de referencia:** piloto controlado el 15/01/2027 (no equivale a declarar el sistema 100 % terminado).  
**Repositorio:** `Ferreira1823/S.O.S.-PY-FINAL`  
**Rama activa:** `integration/backend-monitoring-e2e-2026-12-21`  
**PR #1 → PR #2:** secuencia de integración (44 + 60 commits); ambas siguen en borrador, sin merge. **PR #3/#4:** documentación/auditoría aisladas. **PR #5:** cambio de titularidad conciliado en la rama activa; PR original sigue en borrador y su diff debe revisarse para cierre/supersesión.

## Estado confirmado

- `main` permanece intacta; no hubo merge ni despliegue.
- La rama de integración contiene avances en autenticación, almacenamiento local, outbox SOS particionada por UID/servidor, servicios de emergencia y componentes base.
- `panic_button_flutter-master.zip` está disponible en la Biblioteca; integridad ZIP PASS, 282 entradas, SHA-256 `321bef363328dd346e78c6b03fd933692ea2f98108f7311918a92c9b45c96f76`.

## Iteración completada: perfil ciudadano

- Restaurado y adaptado `mobile/panic_button_flutter-master/lib/screens/profile_screen.dart`.
- Agregados tests widget para defaults sin datos ficticios y guardado local con consentimiento médico desactivado.
- Se preservan datos preexistentes del perfil y se evita enviar rutas locales de imagen a Firestore.
- Commits publicados: `81f28c73df650ded63fd227c8bee31e824e25dfa`, `3135a0dfb1d460103628888637050a595c115ae4`.
- **Validación Flutter:** pendiente. No hay SDK local y no se reporta test/build PASS.

## Iteración completada: StatusCard

- Restaurado `mobile/panic_button_flutter-master/lib/widgets/status_card.dart` como componente autónomo.
- Adaptado a las APIs vigentes de `PermissionService`, `StorageService` y `ConnectivityService` verificadas en la rama.
- Eliminada la navegación hacia `PermissionSettingsScreen`, que todavía no existe en la rama y habría dejado un import roto.
- Añadidas comprobaciones de `mounted` antes de actualizar estado tras operaciones asíncronas.
- Commit publicado: `da0c81057c57227431fa5d1354b94342194eb9d0`.
- Validación estructural por lectura posterior del archivo: confirmado que no importa la pantalla ausente, conserva el stream de conectividad y protege actualizaciones asíncronas con `mounted`.
- **No ejecutado:** `flutter analyze` ni `flutter test`; sigue faltando el SDK.

## Iteración de inspección: PanicHomeScreen

- Revisado el archivo original `lib/screens/panic_home_screen.dart` (18.475 bytes).
- No se publicó porque la rama carece de dependencias directas y transitivas importantes: EmergencyActiveScreen, HistoryScreen, StatusCard (ahora restaurado), CommandCenterDrawer y SecurityPinModal, además de otras pantallas enlazadas.
- Copiar únicamente PanicHomeScreen provocaría imports no resueltos. Copiar todos los módulos sin conciliar servicios actuales podría revertir correcciones de seguridad y outbox.
- Resultado: se mantiene el bloqueo hasta recuperar dependencias compatibles.

## Iteración completada: reintento de evidencias por titular (conciliación PR #5)

- Se integró en la rama activa la corrección de PR #5; no se fusionó la PR ni se tocó `main`.
- `canPromptEvidenceForUser` limita la cola de pendientes al UID propietario y solo muestra consentimientos pendientes o reintentos fallidos.
- Los bloqueos por cambio de cuenta conservan el consentimiento/estado previo y registran el motivo/fecha, evitando que otra cuenta consuma el turno.
- Se revalida el UID después de renovar el Firebase ID token.
- Se ampliaron pruebas para titular correcto/incorrecto, reintento consentido y estados rechazado/subido.
- Commits publicados: `50c31dcbe3a803e02d70bac2a4a65736cb81ebee`, `6d8956d2d7333b707e0766357c17c319ac9adbd3`, `9e72766b5dbca16a1b9412a4d2f16b7f96863ac6`.
- **Validación Flutter:** pendiente por falta de SDK; no se declara PASS.

## Conciliación de ramas confirmada

- PR #1 (`integration/unification-audit-2026-12-20`) desciende de `integration/source-import-2026-12-19` por 44 commits.
- PR #2 (`integration/backend-monitoring-e2e-2026-12-21`) desciende de la cabeza de PR #1 por 60 commits.
- PR #3 y #4 agregan un documento cada una; no duplican código de aplicación.
- PR #5 comparte tres archivos de evidencias con la línea de integración; su corrección se aplicó sobre la cabeza actual. La PR original permanece abierta en borrador y no debe fusionarse a ciegas.
- No se fusionó ninguna PR ni se modificó `main`.


## Iteración completada: pantalla de permisos del dispositivo

- Restaurada `mobile/panic_button_flutter-master/lib/screens/permission_settings_screen.dart` desde el ZIP y adaptada al contrato actual de `PermissionService` y `ConfigService`.
- La pantalla consulta y permite solicitar ubicación y notificaciones; en Android muestra además exclusión de optimización de batería y acceso de accesibilidad para botones físicos.
- Se retiraron acciones heredadas no soportadas por los servicios actuales (solicitud de SMS y permiso de superposición); no se inventaron métodos ni se añadieron dependencias.
- Se corrigió el guardado de conectividad Firebase para esperar la operación asíncrona y evitar actualizaciones de estado tras desmontar el widget.
- Validación estática posterior a la publicación: imports y llamadas comprobados contra los servicios vigentes; no quedan referencias a los métodos heredados no disponibles.
- Commit publicado: `69ed326b6686987137189ac8612057f6c7e4974e`.
- **Pendiente:** `flutter analyze`, pruebas widget y build Android; Flutter/Dart SDK no está instalado en el entorno de ejecución, por lo que no se declaran PASS.

## Iteración completada: contactos de emergencia

- Restaurada `mobile/panic_button_flutter-master/lib/screens/contacts_screen.dart` y adaptada a las APIs presentes en la rama.
- Importación desde agenda con permiso explícito, alta manual, listado y eliminación; persistencia local en `StorageService` y sincronización Firestore con `SetOptions(merge: true)` para tolerar documentos de usuario aún no creados.
- Se corrigió un riesgo heredado: el botón antiguo decía “Probar SMS” pero el servicio no envía SMS y el código original invocaba notificaciones sin `isTest: true`. Ahora se presenta como prueba de aviso, marca `isTest: true`, no usa coordenadas ficticias 0,0 y cancela la prueba si no hay ubicación autorizada/disponible.
- Se verifica el ciclo de vida del widget tras operaciones asíncronas y se liberan los controladores del diálogo.
- Dependencias comprobadas en `pubspec.yaml`: `flutter_contacts`, `permission_handler`, `cloud_firestore`, `firebase_auth` y `geolocator`; las clases de fondo/estilo y servicio de notificaciones existen en la rama.
- Commit publicado: `adc50a36dfb806493e1a6c56907347aeaa78eab1`.
- Validación estática de imports y firmas contra archivos vigentes: PASS. **No ejecutado:** `flutter analyze`, `flutter test` ni build Android; el entorno no dispone de Flutter/Dart SDK.

## Iteración completada: historial de alertas y detalle

- Restauradas `history_screen.dart` y `history_detail_screen.dart` en la rama de integración.
- Corrección de contrato de datos: `EmergencyRepository.createEmergencyRecord` escribe el propietario como `userId`; la consulta del historial ahora filtra por `userId == FirebaseAuth.currentUser.uid`, no por la ruta inexistente `userProfile.uid`.
- El detalle consulta la subcolección `logs`, muestra fechas/estado/ubicación y mapa cuando existe un `GeoPoint`. Si no existe ubicación, muestra “Ubicación GPS no registrada”; no centra el mapa en coordenadas ficticias 0,0.
- Se manejan sesión ausente, carga, colección vacía y errores de Firestore.
- Commits publicados: `4a22008bba8eb47ab4257bffbfa2da0c1788e50a` (historial) y `44a802af48a7a8e5e0b03c6f513636788b8f19a4` (detalle).
- Validación estática de dependencias/contratos: pendiente de completar con lectura posterior de los archivos publicados. No se ejecutaron `flutter analyze`, `flutter test` ni build; el entorno carece de Flutter/Dart SDK.

## Iteración completada: seguimiento GPS en vivo

- Restaurada `mobile/panic_button_flutter-master/lib/screens/tracking_settings_screen.dart` en la rama de integración.
- Adaptada a los servicios vigentes: `LocationService.determinePosition()` y `watchEmergencyLocation()`, `ConnectivityService.connectionStream/statusStream/emit()` y el estado de `HomeController`.
- El stream GPS usa la configuración multiplataforma del servicio existente, en lugar de forzar `AndroidSettings` desde la pantalla.
- La vista maneja GPS denegado/no disponible con reintento; no inventa coordenadas ni centra el mapa en 0,0. Cancela sus suscripciones al desmontarse y protege actualizaciones con `mounted`.
- La solicitud de refuerzos valida ID de emergencia y conexión antes de emitir; la UI no afirma envío cuando está offline.
- Validación estática por lectura posterior del archivo y contraste de imports/firmas contra servicios de la rama: PASS. **No ejecutado:** `flutter analyze`, `flutter test` ni build; el entorno no dispone de Flutter/Dart SDK.
- Commit de código publicado: `3671b0302a4461b9ae446f4a578e23cc84fc9906`.

## Inspección de EmergencyActiveScreen — bloqueada por autenticación de cierre

- Revisado el archivo original del ZIP y los servicios actuales de la rama.
- Dependencias existentes y compatibles a nivel de símbolos: `ConnectivityService`, `StorageService`, `BiometricService`, `HomeController`, `flutter_map`, `geolocator`, `vibration`, `GlassToast` y `PulseMarker`.
- Dependencia ausente: `SecurityPinModal`. La pantalla original la usa como puerta antes de llamar a `HomeController.deactivateEmergency()`.
- Hallazgo de seguridad confirmado en la rama: `StorageService.securityCode` conserva el fallback `'1234'`; no existe `SecurityCodeScreen` ni `SecurityPinModal` en la rama.
- El ZIP fuente tampoco demuestra la migración a seis dígitos: su `SecurityCodeScreen` valida cuatro dígitos y su `SecurityPinModal` acepta cuatro.
- No se restauró `EmergencyActiveScreen` ni el modal: integrarlos juntos sin resolver primero la política de credenciales dejaría el cierre de emergencia expuesto al fallback débil.
- **Próxima tarea:** conciliar la configuración segura de contraseña/PIN de seis dígitos (si existe en otra fuente o commit) con `StorageService`, pruebas y flujo de configuración; eliminar el fallback público antes de habilitar la pantalla de cierre.



## Hitos para el piloto controlado — 15/01/2027

1. **App ciudadana:** registro/login, perfil, contactos, permisos, activación SOS, GPS, seguimiento, refuerzo, cancelación/cierre e historial.
2. **Backend y datos:** persistencia, deduplicación, ACK/outbox, titularidad UID, auditoría, validación de evidencias y manejo de fallos de red.
3. **Centro de monitoreo:** recepción de alertas, mapa, estados, asignación, notificaciones y cierre trazable.
4. **App policial:** recepción/asignación, navegación, actualización de estado y confirmación de atención.
5. **Pruebas E2E:** ciudadano → backend → monitoreo → móvil policial → cierre; escenarios offline, permisos denegados, duplicados y reconexión.
6. **Operación piloto:** seguridad, privacidad/consentimiento, respaldo, monitoreo, responsables, protocolo de incidentes y aceptación institucional.

## Bloqueos y puertas de calidad

- Flutter/Dart SDK y runners de CI para `flutter test`, `flutter analyze`, builds Android/iOS.
- Pantallas faltantes de PanicHomeScreen; ver `BLOQUEOS.md`.
- Configuración Firebase real por plataforma; no inventar credenciales.
- Conciliar PR #5 con la cabeza actual de PR #2 antes de fusionar.
- Validar build React/TypeScript, backend Node/SQLite y staging Firebase.
- Probar el circuito E2E con datos de prueba y dispositivos reales.
- No declarar conexión institucional a 911/CCTV ni autorización de piloto sin acuerdos y pruebas.

## Reglas de ejecución

- Una tarea atómica por iteración: código + prueba/validación mínima + actualización de este plan y `BLOQUEOS.md`.
- Publicar bloques en la rama activa; mantener PRs en borrador y `main` sin cambios hasta autorización.
- No copiar carpetas completas ni reintroducir versiones antiguas de servicios.
- No declarar tests, builds, integraciones ni porcentaje completado sin evidencia reproducible.


## Conciliación de PIN de seis dígitos — auditoría ampliada de fuentes

- Se revisó el informe histórico `docs/FASE5B_AVANCE_COMPONENTE_APP_CIUDADANA.md` (19/12/2026), que declara PIN de seis dígitos y `flutter_secure_storage`. La declaración no coincide con las fuentes de código recuperadas.
- Se recuperaron de Library y se verificó la integridad ZIP de `DOC-20261220-WA0021.zip` (SHA-256 `e494314b13767517561d65090e03a114146a8fc09c69e2b0c1243f1cbbb86dfc`) y de los tres paquetes V4 (original, auditado y re-auditado). También se inspeccionó el ZIP Flutter original y los paquetes de parche V3/21-12.
- En DOC-20261220 y en los tres V4, `pubspec.yaml` no declara `flutter_secure_storage`; `StorageService` guarda `security_code` en SharedPreferences y conserva fallback `1234`; `SecurityCodeScreen` y `SecurityPinModal` limitan el código a cuatro dígitos. Los hashes de los archivos de PIN y pantallas son idénticos en DOC y V4; V4 solo contiene cambios adicionales en `StorageService` que no migran el PIN.
- Los paquetes de parche V3/21-12 no contienen una implementación alternativa del PIN ni la dependencia de almacenamiento seguro. La rama activa tampoco contiene esos cambios. La búsqueda de código y la inspección de ramas/PRs no recuperaron otra implementación.
- Resultado: no existe código real verificable de seis dígitos/almacenamiento seguro entre las fuentes disponibles. La documentación histórica demuestra una decisión de diseño reportada, no una implementación recuperable. No se debe portar el modal de cuatro dígitos ni activar el cierre con fallback.
- **Bloqueo crítico:** para cumplir literalmente la recuperación solicitada falta la fuente/commit que contenga la implementación de seis dígitos y su migración segura. Se detiene aquí la integración de modal y pantalla activa; no se sustituye silenciosamente por una reimplementación distinta.
