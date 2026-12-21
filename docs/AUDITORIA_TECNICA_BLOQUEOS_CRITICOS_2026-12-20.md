# Auditoría técnica de continuidad — 20/12/2026

## Alcance y método

Inspección directa del árbol Git de `integration/unification-audit-2026-12-20`, PR #1, módulos Node.js de políticas/autenticación/evidencias y servicios Flutter ciudadanos. Esta revisión es estática; no equivale a ejecutar las pruebas ni a certificar el despliegue.

## Hallazgos confirmados

### 1. Backend ejecutable ausente en el árbol auditado — BLOQUEANTE

En `dashboard/emergency-dashboard-master/` están presentes módulos auxiliares (`mobile_auth.js`, `api_route_auth.js`, `evidence_upload_policy.js`, `evidence_stream_upload.js`, `authz.js`, etc.), pero no aparece `server.js`, ni otro punto de entrada del servidor en ese directorio. El script npm declara `server: node server.js`. La prueba `tests/pilot_dispatch_safety.test.js` también intenta leer `server.js`.

Consecuencia: no se puede verificar desde esta rama que los módulos se conecten realmente a rutas HTTP, que la carga de evidencias derive UID del token, que compruebe propiedad de emergencia o que el despacho quede protegido por permisos. No crear un servidor sustituto sin recuperar la implementación funcional y sus dependencias/configuración.

### 2. Outbox ciudadano — BLOQUEANTE DE AISLAMIENTO

`storage_service.dart` mantiene una sola clave global `pending_critical_messages`. Los sobres no quedan particionados por UID Firebase ni por servidor. El mutex protege read-modify-write dentro de un isolate, pero no proporciona bloqueo entre isolates/procesos. Un cambio de sesión podría permitir que mensajes antiguos se transmitan bajo la sesión nueva si el transporte no valida propietario.

### 3. Evidencias móviles — CORRECCIÓN CLIENTE PARCIAL

La rama ahora conserva UID al iniciar la captura y exige coincidencia con la sesión activa al cargar, con una segunda comprobación tras el diálogo de consentimiento. Los registros antiguos sin UID verificable quedan bloqueados.

Límite: el cliente no sustituye la autorización de servidor. Además, `audio_video` captura video con audio habilitado, mientras el cliente etiqueta la solicitud como `video/mp4`; el servidor debe definir y validar MIME real y modo permitido. No hay punto de entrada disponible para verificarlo.

### 4. Recuperación de captura interrumpida

La recuperación conserva el mapa activo y lo convierte en evidencia pendiente. Debe verificarse que los registros recuperados tengan titular original y no se ofrezcan para envío si el UID falta. La política de carga actual bloquea UID ausente, lo cual es seguro respecto a atribución cruzada, pero puede requerir revisión manual de archivos históricos.

### 5. Pruebas y CI

Los tests Node.js de políticas existen, pero no se han ejecutado en este entorno. La prueba `pilot_dispatch_safety.test.js` depende de `server.js` ausente y no puede demostrar seguridad en este estado del árbol. GitHub Actions ha fallado previamente sin exponer pasos ni logs; no se afirma que compilaciones Flutter/Android/iOS hayan pasado.

## Prioridades para cerrar los riesgos

1. Recuperar el backend ejecutable original y configuración no secreta; confirmar punto de entrada y dependencias.
2. Integrar autenticación Firebase en cada ruta móvil con UID exclusivamente derivado del ID token.
3. Autorizar acceso a emergencia y evidencia en servidor por propietario/rol; rechazar acceso cruzado entre dos cuentas.
4. Implementar outbox ciudadano versionado y particionado por UID + servidor, con cuarentena de datos heredados sin propietario; nunca reenviar pendientes antiguos usando otra sesión.
5. Verificar aislamiento entre isolates/procesos o mover la cola a almacenamiento transaccional apropiado.
6. Ejecutar tests Node y Flutter, análisis estático y builds en runners disponibles.
7. Mantener PR en borrador hasta superar los gates; no fusionar a `main`.

## Decisión

No se recomienda piloto real ni exposición de endpoints de evidencia mientras los puntos 1–3 no estén verificados. Esta auditoría identifica bloqueos y delimita lo que falta; no declara resueltos los riesgos.
