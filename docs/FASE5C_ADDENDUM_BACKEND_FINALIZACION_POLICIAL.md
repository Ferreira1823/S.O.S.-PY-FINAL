# S.O.S PY FINAL — JORGE FERREIRA
## Anexo técnico del Dashboard/API — finalización de asignaciones policiales

**Fecha:** 19-12-2026  
**Motivo:** habilitar desde la app policial el cierre formal de una asignación y la liberación de la unidad.

## Endpoint incorporado

`POST /api/police/mobile/assignments/:id/complete`

Protegido por `requirePoliceAgent`; la unidad se obtiene de la identidad institucional autenticada, no de un ID de unidad enviado libremente por el cliente.

## Validaciones

- ID de asignación con formato esperado.
- Desenlace permitido: `attended`, `false_alarm`, `transferred` u `other`.
- Observaciones de hasta 1000 caracteres; se eliminan caracteres de control.
- Para el desenlace `other`, las observaciones son obligatorias.
- `clientEventId` opcional con formato acotado para idempotencia.
- La asignación debe pertenecer a la unidad autenticada y estar en `on_scene`.

## Transacción

`database.completePoliceAssignment` utiliza `BEGIN IMMEDIATE` para:

1. Confirmar asignación, unidad y estado.
2. Cambiar asignación a `completed` y fijar `released_at`.
3. Devolver la unidad a `available`.
4. Insertar el evento `police_assignment_completed` en el historial de emergencia.
5. Confirmar la transacción.

Un reintento sobre una asignación ya completada devuelve éxito idempotente sin duplicar el evento. La ruta notifica la actualización de asignación y refresca el tablero de unidades.

## Pruebas

- `node --check server.js database.js police_completion_policy.js`: PASS.
- `tests/police_completion_policy.test.js`: PASS.
- `tests/police_realtime_policy.test.js`: PASS con estado `completed`.
- `tests/police_transactions_sqlite_test.py`: PASS en escenario de transición, liberación, evento e idempotencia.
- Suite completa `scripts/verify-sospy.sh`: 20 pruebas Node y 10 pruebas SQLite PASS.

La prueba SQLite reproduce el escenario transaccional; todavía falta ejecutar la integración del método Node con la base de datos del entorno de pruebas y validar el flujo desde dispositivos Android.

## Pendiente

- Ejecutar prueba de integración real con base SQLite del servidor.
- Confirmar que la vista de historial del operador muestre el evento y el desenlace.
- Validar con unidad de pruebas el ciclo completo desde asignación hasta disponibilidad.
- No habilitar para producción sin aprobación institucional y pruebas operativas.