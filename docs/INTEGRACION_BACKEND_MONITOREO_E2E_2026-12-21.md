# Integración Backend–Centro de Monitoreo–Policía: contrato y aceptación E2E

**Fecha:** 21/12/2026  
**Rama de trabajo:** `integration/backend-monitoring-e2e-2026-12-21`  
**Estado:** especificación de integración y matriz de aceptación; no certifica que los servicios estén conectados ni que el piloto esté autorizado.

## 1. Objetivo del bloque

Cerrar el contrato de extremo a extremo sin reconstruir módulos existentes: una activación SOS debe conservar un identificador estable desde el móvil hasta el backend y el panel; un operador autorizado debe revisar y asignar manualmente; la app policial solo debe recibir asignaciones autorizadas; cada transición debe quedar auditada.

## 2. Flujo canónico

1. La app ciudadana crea un evento SOS persistente con identificador idempotente, UID propietario, fecha/hora y estado inicial.
2. La app transmite por HTTPS/Socket.IO con token Firebase vigente. La ubicación se acompaña de precisión, timestamp y fuente; si está obsoleta se etiqueta como tal.
3. El backend verifica token, UID, propiedad del incidente, esquema, tamaño, idempotencia y límites. El propietario nunca se deriva de un campo enviado por el cliente.
4. El backend persiste evento y transición antes de emitir confirmación. La respuesta incluye el mismo `emergencyId`, `eventId`, estado y marca temporal.
5. El panel recibe el evento solo para operadores con rol y ámbito autorizados; una reconexión recupera el estado desde la API, no desde memoria efímera del socket.
6. El operador revisa y realiza la asignación explícita. La IA puede aportar sugerencias, pero no cambia el estado de despacho ni selecciona un destinatario por sí sola.
7. El backend valida rol, ámbito, unidad y estado actual antes de crear la asignación. La app policial recibe solo los datos mínimos de la asignación y confirma recepción por ID.
8. Los estados policiales se aceptan solo en secuencia permitida, quedan vinculados al UID/agente autenticado y generan un registro de auditoría.
9. El cierre requiere actor autorizado, motivo/código de resultado y registro de tiempo; el cliente no puede cerrar unilateralmente un incidente institucional.

## 3. Contrato mínimo de evento

Campos de referencia (los nombres finales deben alinearse con los DTO/modelos existentes antes de codificar):

| Campo | Regla |
|---|---|
| `eventId` | UUID/ID estable, único por evento y usado para idempotencia |
| `emergencyId` | ID estable de expediente; no cambia al reintentar |
| `ownerUid` | Derivado por el servidor del token verificado |
| `eventType` | Enumeración permitida: SOS activado, ubicación actualizada, cancelación solicitada, ACK, cambio de estado |
| `occurredAt` | Hora declarada por el cliente, conservada como dato no confiable |
| `receivedAt` | Hora del servidor, autoritativa para recepción |
| `location` | lat/lon validados, precisión en metros, timestamp y antigüedad |
| `payloadVersion` | Versión explícita para compatibilidad |
| `idempotencyKey` | Única dentro del ámbito del propietario y operación |

No aceptar `ownerUid`, rol, actor institucional, prioridad final o asignación como autoridad cuando provengan del cuerpo del cliente.

## 4. Reglas de estado

Máquina mínima propuesta, sujeta a compatibilidad con estados ya existentes:

- `received`: persistido por backend.
- `reviewing`: tomado por un operador autorizado.
- `assigned`: asignación humana registrada.
- `accepted`: unidad/agente autenticado confirma recepción.
- `en_route`: agente autorizado informa desplazamiento.
- `on_scene`: agente autorizado informa llegada.
- `resolved`: operador autorizado registra resolución.
- `closed`: cierre administrativo autorizado.

Las transiciones deben validarse en servidor con estado esperado (optimistic concurrency/version). Rechazar transiciones fuera de orden, repetidas con payload distinto o realizadas por actores sin ámbito. Cancelación ciudadana se registra como solicitud y no borra el expediente ni sustituye el criterio del operador.

## 5. Seguridad y privacidad obligatorias

- Verificar Firebase ID token en cada canal HTTP y en el handshake/socket; revalidar identidad en operaciones sensibles.
- RBAC y alcance por incidente/organización/unidad en servidor; ocultar botones en UI no constituye autorización.
- No confiar en UID, rol, unidad, estado ni propietario suministrados por el cliente.
- Idempotencia y transacciones en persistencia antes de emitir ACK.
- Los ACK de outbox deben coincidir con propietario, servidor, `emergencyId` y `eventId`; un ACK externo no debe borrar cola SOS.
- Evidencias: autorización por expediente y propietario en servidor, consentimiento explícito, MIME/tamaño/hash verificados, almacenamiento privado y acceso temporal auditado.
- Minimizar datos transmitidos a la unidad; no exponer identidad/datos personales innecesarios a otros operadores.
- La IA no despacha, no detiene personas, no concluye identidad y no cierra incidentes.

## 6. Matriz de pruebas de aceptación

| ID | Prueba | Resultado exigido |
|---|---|---|
| E2E-01 | SOS online con una cuenta ciudadana | Un expediente persistido y un ACK con IDs coincidentes |
| E2E-02 | Reenvío del mismo evento | No duplica expediente ni cronología |
| E2E-03 | SOS offline y reconexión | Entrega FIFO/idempotente; no atribuye evento a otra cuenta |
| E2E-04 | Cambio de cuenta con cola pendiente | La cuenta nueva no transmite ni confirma la cola anterior |
| E2E-05 | Operador sin rol/ámbito | API y socket deniegan acceso |
| E2E-06 | Operador autorizado asigna unidad | Asignación manual auditada; IA no puede invocar despacho |
| E2E-07 | App policial de otra unidad | No ve ni modifica la asignación ajena |
| E2E-08 | ACK duplicado o de otro incidente | Rechazado/no-op; no elimina otro mensaje |
| E2E-09 | Transición fuera de secuencia | Rechazada y auditada |
| E2E-10 | Reconexión del panel | Recupera snapshot persistido y continúa cronología |
| E2E-11 | Evidencia de otro UID/incidente | Denegada por servidor; archivo local no se borra |
| E2E-12 | Reinicio del backend | Expediente, asignación y auditoría recuperados desde persistencia |
| E2E-13 | GPS antiguo/impreciso | UI lo etiqueta con precisión/antigüedad; no lo muestra como actual |
| E2E-14 | Cierre sin rol o motivo | Rechazado |

## 7. Evidencia técnica que falta antes de declarar PASS

1. Inventario del backend y dashboard incorporados en la rama de integración (la auditoría previa identificó que el servidor del ZIP no estaba aún en el árbol auditado).
2. Builds y pruebas con versiones de Node, Flutter y dependencias fijadas.
3. Prueba real del método transaccional SQLite desde Node `sqlite3`, incluyendo dos conexiones, concurrencia, rollback y colisión idempotente.
4. Smoke HTTP real con Firebase Auth de staging y datos sintéticos.
5. Socket.IO real con dos roles, dos cuentas y reconexión.
6. Dashboard build y prueba de actualización/recuperación de estado.
7. Pruebas móviles en al menos dos dispositivos Android; iOS requiere runner/macOS y Xcode.
8. Revisión de seguridad de reglas Firebase, almacenamiento, secretos, retención y restauración.

## 8. Criterio de cierre

Este bloque solo puede marcarse **PASS** cuando todos los casos E2E-01 a E2E-14 tengan resultado reproducible, logs sanitizados, commit SHA, versión de herramientas y responsable. Cualquier fallo de aislamiento, pérdida/duplicación SOS, autorización indebida o exposición de evidencia es **NO-GO**.

La fecha objetivo del 15/01/2027 no anula estos criterios. Si falta integración institucional autorizada, la entrega se limita a staging/demostración técnica y no se declara operación de emergencias reales.
