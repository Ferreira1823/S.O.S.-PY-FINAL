# Validación backend y límites de evidencia — 21/12/2026

## Resultados reproducidos localmente sobre el ZIP recuperado con el parche V3 aplicado

- `node --check server.js`: PASS.
- `node --check database.js`: PASS.
- `node --test tests/*.test.js`: 19/19 PASS.
- `python3 tests/evidence_limits_concurrency_sqlite_test.py`: PASS.
- Los diez scripts SQLite independientes del ZIP: PASS.
- `python -m unittest discover` encuentra 0 pruebas porque los scripts existentes son ejecutables independientes, no casos `unittest`; no se cuenta como suite.

## Resultado de GitHub Actions

- Ejecución #172 (commit `abb6b27ab02ffbae23961a2540a94f146e6ed7fe`) terminó en `failure`.
- Los cuatro jobs (`backend-and-database`, validación Flutter y builds policiales Android/iOS) aparecen sin pasos ejecutados (`steps=[]`) y sin logs disponibles.
- Por tanto el resultado no demuestra fallo de compilación ni permite declarar CI PASS. Se mantiene el bloqueo de asignación de runners ya documentado.

## Limitaciones que siguen abiertas

- No se pudo completar `npm ci`: la instalación quedó bloqueada/agotó el tiempo del entorno. Por tanto no se declara que `sqlite3` esté instalado.
- La prueba Python verifica semántica de bloqueo `BEGIN IMMEDIATE`, cuota e inserción atómica a nivel SQLite; no invoca el método Node `createEmergencyEvidenceRecordWithinLimits`.
- Pendiente: integración Node + paquete `sqlite3` real, dos conexiones concurrentes, rollback y colisión idempotente.
- Pendiente: smoke HTTP, Socket.IO, Firebase de staging, build React/TypeScript y pruebas Flutter.
- La rama de integración no debe fusionarse ni habilitarse para emergencias reales hasta cerrar estos bloqueos.

## Guardarraíl añadido

`scripts/verify-backend-acceptance.sh` detiene la verificación con NO-GO si `server.js` o `database.js` no existen en la rama. Esto evita que una suite de políticas aisladas se confunda con un backend integrado.

## Hallazgo adicional de dependencias del dashboard recuperado

La inspección del `package-lock.json` del ZIP detectó una incompatibilidad declarada: el proyecto fija React 18.3.1 y React-Leaflet 4.2.1, pero `react-leaflet-cluster@4.0.0` exige React/React DOM 19 y React-Leaflet 5. La versión 4 introdujo explícitamente ese cambio incompatible. No se cambió a ciegas: la rama auditada todavía no contiene el árbol completo de frontend para adaptar imports y estilos.

Corrección propuesta para la conciliación: mantener React 18/React-Leaflet 4 y fijar `react-leaflet-cluster@3.1.1` (compatible con React 18 y React-Leaflet 4), o migrar todo el frontend coordinadamente a React 19/React-Leaflet 5. La decisión debe acompañarse de lockfile regenerado y build real. En la línea 3 también deben importarse explícitamente los CSS de clustering según la guía del paquete.

Fuentes: release notes del paquete y su historial de versiones; no se ha ejecutado build que certifique la corrección.
