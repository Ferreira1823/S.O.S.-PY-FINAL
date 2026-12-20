# Corrección de aislamiento del outbox policial

**Fecha:** 20/12/2026  
**Rama:** `integration/unification-audit-2026-12-20`

## Hallazgo

La cola policial estaba almacenada bajo una única clave global (`sospy_police_outbox_v1`). Además, el cierre de sesión borraba toda la cola. Esto no permitía demostrar separación por agente/servidor y podía perder acciones legítimas que todavía no se habían sincronizado.

## Corrección aplicada

- La cola nueva usa una clave v2 derivada de la URL del servidor y del UID autenticado de Firebase.
- Cada instancia de `PoliceOutbox` conserva el UID propietario.
- Antes de enviar un evento pendiente, la app comprueba que el UID de la sesión actual siga siendo el propietario de esa cola. Si cambió o la sesión desapareció, se detiene el envío y el evento queda pendiente.
- El cierre de sesión ya no borra las acciones pendientes. Al volver a iniciar sesión con el mismo UID y servidor, la cola correspondiente puede reanudarse.
- Los datos de la antigua clave v1 se dejan intactos y no se migran automáticamente: el propietario de esos eventos no está demostrado y reasignarlos podría atribuir acciones a otro agente.
- Se agregó almacenamiento inyectable para pruebas deterministas y serialización de operaciones read-modify-write.
- Las pruebas cubren separación entre cuentas/servidores, limpieza limitada al ámbito propio, 24 inserciones concurrentes sin pérdida, inserción durante flush, retención FIFO ante fallo de red y actualización de ubicación sin borrar acciones.

## Estado de validación

- Cambios publicados en la rama de auditoría y solicitud PR #1.
- Las ejecuciones CI #124, #126 y #130 terminaron con los cuatro jobs en failure, pero GitHub reportó `runner_id=0`, `runner_name` vacío y `steps=[]` en todos; terminaron en 2–7 segundos sin iniciar ningún paso. No hay evidencia de que el código haya sido ejecutado por esos jobs.
- Se disparó una nueva ejecución al actualizar las pruebas. Hasta disponer de un runner real, CI permanece BLOQUEADO por infraestructura y no se marcan las pruebas Flutter como PASS.
- Se volvió a ejecutar `scripts/verify-sospy.sh` sobre el ZIP base: sintaxis backend PASS, 19 pruebas Node PASS y 10 pruebas SQLite PASS. TypeScript/React y Flutter/Dart quedaron SKIP por dependencias/SDK ausentes.
- Flutter SDK no está disponible en el entorno local actual; no se afirma que `flutter analyze`, `flutter test` ni builds Android/iOS hayan pasado.

## Decisión de seguridad

No se elimina ni se reatribuye automáticamente ninguna cola heredada. La conciliación de eventos legacy queda pendiente de una fuente que identifique inequívocamente su cuenta y servidor de origen.
