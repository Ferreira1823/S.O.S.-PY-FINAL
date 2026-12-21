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

La inspección del `package-lock.json` del ZIP detectó que `react-leaflet-cluster@4.0.0` exige React/React DOM 19 y React-Leaflet 5, mientras el dashboard fija React 18.3.1 y React-Leaflet 4.2.1. La versión 4 introdujo explícitamente ese cambio incompatible.

**Corrección aplicada en esta rama:** `dashboard/emergency-dashboard-master/package.json` ahora fija `react-leaflet-cluster@3.1.1`, compatible con React 18 y React-Leaflet 4. Queda pendiente importar los CSS de clustering requeridos por la línea 3 en el entry point del frontend y regenerar/validar lockfile con acceso al registry; la rama auditada aún no contiene el árbol completo de frontend. No se declara build PASS.

Fuentes: release notes del paquete y su historial de versiones; el build sigue pendiente.
