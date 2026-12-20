# Auditoría del circuito SOS → 911 → unidad policial — 2026-12-20

## Alcance revisado
Se contrastaron los contratos de mensajes de la app ciudadana, el procesamiento secuencial del servidor, la persistencia SQLite de emergencias/asignaciones, los endpoints de la app policial, el canal Socket.IO de agentes y la cola local de acciones policiales.

No se ejecutó una prueba E2E con servidor desplegado, Firebase real ni dispositivos físicos. No se modificó código de producción ni se hizo despliegue.

## Pruebas ejecutadas
- Node: `tests/police_workflow.test.js`, `tests/mobile_message_order.test.js`, `tests/police_realtime_policy.test.js`, `tests/location_quality.test.js`, `tests/police_unit_recommendations.test.js`, `tests/mobile_auth.test.js`: **6/6 aprobadas**.
- Python: `tests/police_transactions_sqlite_test.py`: **PASS**.
- Python: `tests/police_unit_location_join_sqlite_test.py`: **PASS**.
- Un primer intento de invocarlas mediante `unittest` no descubrió casos porque son scripts ejecutables, no clases unittest; se reejecutaron directamente y ambas terminaron PASS.

## Flujo confirmado en código
1. La app ciudadana guarda el mensaje crítico SOS en su cola local antes de enviarlo.
2. El mensaje `emergency_activated` se procesa en serie por conexión móvil; el servidor valida el Firebase ID token y obtiene el UID del token, no del perfil recibido.
3. El backend crea la emergencia en SQLite de forma idempotente y responde `emergency_received_ack`; la app retira de la cola sólo el mensaje confirmado. Los rechazos no se borran automáticamente.
4. La ubicación se envía como mensaje separado después de la activación; el backend comprueba titularidad y normaliza ubicación antes de guardarla.
5. El operador autorizado asigna un móvil; el backend verifica que la unidad exista, esté activa y no tenga otra asignación vigente. La asignación se registra transaccionalmente y notifica al canal privado de esa unidad.
6. La app policial obtiene asignaciones por API autenticada, puede confirmar recepción, pasar a `en_route` y luego a `on_scene`; el backend valida que la asignación pertenezca a la unidad autenticada y limita las transiciones.
7. La ubicación policial se envía por endpoint autenticado y se conserva historial. El panel puede consultar historial con permiso `emergency.timeline.view`.
8. El canal Socket.IO policial verifica Firebase UID y vinculación del agente a la unidad. Los eventos en tiempo real contienen sólo identificadores/estado, no coordenadas ni datos personales; la app vuelve a consultar los datos autorizados por API.

## Hallazgo prioritario

### P1 — La app policial puede mostrar “Acción confirmada” cuando el servidor la rechazó
En `mobile/police_response_app/lib/main.dart`, `_sendOutboxItem` devuelve `false` para respuestas HTTP 400, 404 y 409. En `police_outbox.dart`, `flush` contabiliza esas respuestas como `discarded` y las elimina de la cola. Sin embargo, `_action` ignora el resultado `discarded` y sólo consulta cuántos elementos quedan pendientes. Si el servidor rechazó la acción y la cola queda vacía, la interfaz muestra “Acción confirmada por el servidor”. Esto puede inducir al agente a creer que se confirmó recepción o cambio de estado cuando no ocurrió.

**Corrección necesaria:** propagar el resultado `sent/discarded/pending` a `_action`; mostrar confirmación sólo si el elemento concreto fue aceptado, y un mensaje explícito de rechazo cuando fue descartado. Añadir prueba automatizada de los casos 400/404/409 y de éxito. No se aplicó el cambio porque el entorno no dispone de Flutter/Dart para validar el cliente.

## Limitaciones y pendientes
- La app policial declara explícitamente que el seguimiento GPS en segundo plano sólo está habilitado para Android en esta versión; en iOS informa que no está disponible. iOS sigue siendo parte del alcance objetivo y requiere implementación y pruebas nativas propias antes de prometer seguimiento de patrullas en segundo plano.
- El flujo ciudadano crea además un registro auxiliar en Cloud Firestore. El expediente operativo del panel se crea en SQLite por el canal Socket.IO. La disponibilidad y reglas de Firestore deben validarse en el proyecto Firebase autorizado; no se ha demostrado una sincronización bidireccional entre ambos historiales.
- La activación SOS inicial se envía con `contacts: []` en el payload mínimo. En el fragmento de activación revisado no se observó un segundo envío de contactos al servidor. Si el panel debe disponer de contactos de emergencia, hace falta un flujo separado, explícito y protegido para compartirlos; no asumir que ya llegan al 911.
- La ubicación inicial puede no estar disponible al crear el expediente; llega después como `location_update`. La interfaz debe distinguir “pendiente de GPS” de una ubicación válida y mostrar precisión/antigüedad.
- La app policial refresca asignaciones periódicamente como respaldo y escucha eventos Socket.IO; esto no sustituye pruebas de reconexión, token expirado, push real ni funcionamiento con pantalla bloqueada.
- No se verificó la instalación ni la entrega real de FCM/APNs.
- El entorno de revisión no tiene Flutter/Dart/Xcode; no se pudo compilar ni probar en Android/iOS.

## Próximas acciones técnicas
1. Corregir la falsa confirmación de acciones policiales y añadir pruebas del resultado de la cola.
2. Definir y probar el flujo autorizado de contactos de emergencia (si forma parte del expediente visible al 911).
3. Completar la implementación nativa iOS para seguimiento policial en segundo plano y documentar sus límites de sistema.
4. Ejecutar integración con Firebase del proyecto institucional, dos teléfonos Android y un servidor de pruebas; después repetir con iOS.
5. Validar el recorrido completo: SOS, ACK, ubicación, recepción 911, asignación, confirmación, en camino, en el lugar, seguimiento GPS y evidencia.

## Estado de publicación
Documento de auditoría estática y pruebas automatizadas. No equivale a certificación de operación real. Rama de trabajo: `integration/source-import-2026-12-19`. `main` y producción permanecen intactas.
