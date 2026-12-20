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
- Se agregaron pruebas unitarias para separación entre cuentas, separación entre servidores, normalización de barra final y rechazo de ámbitos vacíos.

## Estado de validación

- Cambios publicados en la rama de auditoría y solicitud PR #1.
- La ejecución CI anterior correspondía a un commit previo y terminó sin runner, pasos ni logs accesibles; no se considera una prueba del cambio actual.
- Se disparó una nueva ejecución para el commit actualizado. El resultado debe revisarse antes de marcar estas pruebas como PASS.
- Flutter SDK no está disponible en el entorno local actual; no se afirma que `flutter analyze`, `flutter test` ni builds Android/iOS hayan pasado.

## Decisión de seguridad

No se elimina ni se reatribuye automáticamente ninguna cola heredada. La conciliación de eventos legacy queda pendiente de una fuente que identifique inequívocamente su cuenta y servidor de origen.
