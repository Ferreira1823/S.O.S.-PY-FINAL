# Matriz de trazabilidad inicial — Plan Maestro S.O.S.PY

**Versión:** 0.1  
**Fecha:** 20/12/2026  
**Base:** ZIP `DOC-20261220-WA0021.zip` y rama `integration/source-import-2026-12-19`.

Esta matriz relaciona requisitos, fuentes y pruebas existentes. Es una primera trazabilidad documental; no reemplaza revisión semántica ni pruebas de integración física.

| Requisito / capacidad | Fuentes identificadas | Pruebas/evidencia | Estado al corte |
|---|---|---|---|
| Autenticación y autorización del backend | `dashboard/emergency-dashboard-master/authz.js`, `api_route_auth.js`, `mobile_auth.js` | `tests/authz.test.js`, `tests/api_route_auth.test.js`, `tests/route_auth_matrix.test.js`, `tests/mobile_auth.test.js` | PASS en el script local; validar Firebase institucional en staging |
| Políticas IA, contexto y frescura de fuentes | `ai_assistant_policy.js`, `ai_audio_policy.js`, `ai_context_policy.js`, `ai_source_freshness.js` | `tests/ai_assistant_policy.test.js`, `tests/ai_audio_policy.test.js`, `tests/ai_context_policy.test.js`, `tests/ai_source_freshness.test.js` | PASS local en políticas; proveedor real y fuentes institucionales no conectados |
| Evidencia, permisos, vista previa y streaming | `evidence_upload_policy.js`, `evidence_preview_token.js`, `evidence_stream_upload.js`, `evidence_backup.js` | `tests/evidence_upload_policy.test.js`, `tests/evidence_preview_token.test.js`, `tests/evidence_stream_upload.test.js`, `tests/evidence_backup.test.js` | PASS en backend; hardware, Storage real, consentimiento operativo y cadena de custodia pendientes |
| Calidad y antigüedad de ubicación | `location_quality.js`, `mobile_message_queue.js`, servicios móviles GPS | `tests/location_quality.test.js`, `tests/mobile_message_order.test.js` | PASS en pruebas locales; GPS físico, segundo plano y conectividad variable pendientes |
| Flujo policial, asignación y notificación | `police_workflow.js`, `police_realtime_policy.js`, `police_unit_recommendations.js`, app policial Dart | `tests/police_workflow.test.js`, `tests/police_realtime_policy.test.js`, `tests/police_unit_recommendations.test.js`; GitHub añade `mobile/police_response_app/test/police_outbox_test.dart` | Backend PASS; app Flutter no analizada en este entorno; validar dos agentes/cuentas y FCM |
| Salud, límites y continuidad | `health_policy.js`, `rate_limit.js`, `database.js`, `server.js` | `tests/health_policy.test.js`, `tests/rate_limit.test.js` y suites SQLite | PASS sintaxis/Node/SQLite; restore bajo carga y entorno staging pendientes |
| Esquema, transacciones y restauración SQLite | `database.js`, scripts de migración/backup del dashboard | `tests/police_schema_sqlite_test.py`, `police_transactions_sqlite_test.py`, `evidence_schema_sqlite_test.py`, `ai_snapshot_sqlite_test.py`, `backup_sqlite_test.py`, `migration_backup_sqlite_test.py`, `sqlite_integrity_test.py`, `schema_migrations_sqlite_test.py`, `system_integration_sqlite_test.py`, `police_unit_location_join_sqlite_test.py` | 10/10 scripts PASS en ejecución local |
| App ciudadana: SOS, sesión, cola, permisos y evidencia | `mobile/panic_button_flutter-master/lib/main.dart`, `services/auth_service.dart`, `services/storage_service.dart`, `services/connectivity_service.dart`, `services/location_service.dart`, `services/evidence_capture_service.dart`, `services/evidence_upload_service.dart` | `test/services/storage_service_outbox_test.dart`, `test/shake_detector_test.dart`; el informe 11.2 reporta 8 pruebas Flutter | Fuentes presentes; Flutter analyze/test/build no ejecutados en este entorno. 11.2 no reproducido |
| App policial: sesión, asignación, outbox y ubicación | `mobile/police_response_app/lib/main.dart`, `police_outbox.dart`, `police_background_tracking.dart` | Prueba Dart de outbox disponible solo en rama GitHub; el informe 11.2 reporta 5 pruebas Flutter | GitHub contiene ACK por evento; ZIP devuelve contadores agregados; 11.2 reporta almacenamiento v2 segregado no verificado. Reconciliar las tres variantes antes del piloto; scaffold/plataformas y pruebas físicas pendientes |
| Panel web y build React/TypeScript | `dashboard/emergency-dashboard-master/src/`, `package.json`, `package-lock.json` | `src/App.test.tsx`; informe 11.2 reporta 2 Jest y build con advertencias | Build no ejecutado localmente por dependencias ausentes; reproducir con Node 24/lock |
| Seguridad de datos biométricos | `mobile/panic_button_flutter-master/lib/services/storage_service.dart`, `biometric_service.dart`, `auth_service.dart` | Diferencia SHA verificada: GitHub guarda CI/contraseña en preferencias; ZIP elimina las claves heredadas | Se aplicó en rama de auditoría: migración que elimina CI/contraseña heredados, elimina API de persistencia de credenciales y serializa operaciones de outbox; se agregó prueba Flutter para migración, concurrencia, ACK por emergencia y deduplicación. CI de GitHub falló sin iniciar runners/steps (sin logs); repetición solicitada. Validación local Flutter pendiente |

## Avance técnico incorporado en rama de auditoría

- `storage_service.dart`: eliminación de credenciales biométricas heredadas durante `init`, eliminación de los métodos de escritura/lectura de CI y contraseña, y limpieza de claves al desactivar biometría.
- Outbox ciudadano: serialización de operaciones read-modify-write para evitar pérdida de eventos SOS concurrentes; ACK admite validar también `emergencyId`.
- `test/services/storage_service_outbox_test.dart`: regresiones para migración de credenciales, concurrencia, ACK ligado a emergencia y deduplicación/actualización de ubicación.
- Commit de servicio: `7b5f2c528bf994b3c893c3f267dfdce0df68426a`; commit de pruebas: `e50139ac8af50628ea733e42e809a5a1b412e7fb`.
- CI iniciado para el commit de pruebas; los cuatro jobs terminaron en fallo antes de registrar runner o pasos y no hay logs disponibles. Se solicitó reintento. No se considera una validación técnica aprobada.

## Corrección adicional del outbox policial

- Se identificó que la cola policial v1 utilizaba una clave global y que el logout borraba pendientes. La nueva v2 separa almacenamiento por servidor y UID Firebase, valida la identidad antes de enviar y conserva pendientes al cerrar sesión.
- Se inyectó un adaptador de almacenamiento para pruebas deterministas y se serializaron las operaciones read-modify-write. Se agregaron 9 casos Flutter para aislamiento, limpieza por ámbito, 24 inserciones concurrentes, inserción durante flush, FIFO ante error de red y actualización de GPS.
- La clave heredada v1 queda intacta y sin reatribución automática; hace falta verificar la titularidad antes de migrar sus eventos.
- Las ejecuciones CI recientes no iniciaron runner (runner_id=0, sin pasos); el SDK Flutter local tampoco está instalado. La validación de los nuevos tests sigue PENDIENTE.
- Informe: `docs/CORRECCION_OUTBOX_POLICIAL_AISLAMIENTO_2026-12-20.md`.

## Brechas transversales

1. Comparar semánticamente los 27 pares de rutas comunes con contenido distinto.
2. Recuperar el código privado 11.2 para verificar el outbox cifrado v2 segregado por identidad/servidor y el directorio `controles_fase11`.
3. Completar plataformas nativas Android/iOS de la app policial y builds reales.
4. Ejecutar Flutter analyze/test/build y React/TypeScript build en toolchain reproducible.
5. Validar Firebase Auth/Admin/FCM/Storage, HTTPS, APNs y proveedores autorizados en staging.
6. E2E con al menos dos dispositivos y dos cuentas, incluyendo modo avión, reconexión, revocación, GPS y ACK.
7. Revisar dependencias: el informe 11.2 reporta 76 avisos npm, 15 altos; clasificar exposición y corregir/aceptar formalmente antes del piloto.
8. Aprobar privacidad, retención, respuesta a incidentes, backups y restauración.
9. Obtener autorizaciones institucionales y de participantes para cualquier piloto con usuarios reales.

## Regla de estado

- **PASS:** prueba ejecutada y reproducida en el entorno indicado.
- **REPORTADO:** resultado indicado por el informe privado 11.2, aún no reproducido aquí.
- **PENDIENTE:** requiere SDK, dependencias, servicio real, hardware, revisión o autorización.
- **NO APLICA AL PILOTO:** función expresamente fuera del alcance inicial.

No convertir un PASS unitario o estático en afirmación de integración completa o producción.
