# Bloque 7 — Puertas de aceptación para el piloto controlado

**Objetivo de planificación:** 15/01/2027. Esta fecha corresponde a un piloto controlado, no a autorización para producción ni despliegue institucional general.

## Estado verificado en el código disponible

- La recomendación de móviles es una consulta separada de la asignación.
- La recomendación exige `emergency.assign` y declara `dispatchRequiresOperatorConfirmation: true`.
- La asignación se realiza por una ruta POST separada, exige el mismo permiso, registra al operador autenticado y escribe auditoría.
- La recomendación excluye móviles no disponibles, sin agente vinculado, con GPS vencido, inválido o con precisión fuera del umbral configurado.
- La app policial recibe un evento en tiempo real con identificadores/estado saneados; no se deben incluir datos personales, coordenadas ni URL de evidencia en esa notificación.

## Puertas obligatorias antes de admitir participantes reales

| Puerta | Criterio de aceptación | Evidencia requerida |
|---|---|---|
| G1 — SOS ciudadano | Activación persistida antes de GPS/red; reconexión y ACK sin pérdida ni duplicados | Prueba E2E en Android y iOS, con red caída y restaurada |
| G2 — Recepción 911 | El operador ve el mismo ID, hora, ubicación, precisión y antigüedad | Prueba con servidor y panel conectados |
| G3 — Despacho | Recomendación nunca asigna por sí sola; operador autorizado confirma | Test automatizado + prueba de roles en entorno piloto |
| G4 — App policial | Sólo el agente vinculado ve/acepta la asignación; estados secuenciales | Prueba con dos móviles y dos cuentas institucionales |
| G5 — Privacidad | Datos mínimos por rol; evidencia voluntaria; auditoría de acceso | Revisión de permisos, consentimiento y retención |
| G6 — Continuidad | Backup restaurable, health check, monitoreo y procedimiento de caída | Simulacro documentado de restauración y contingencia |
| G7 — Operación | Capacitación, responsables, soporte, protocolo de escalamiento y cierre | Aprobación formal del responsable institucional del piloto |

## No-go: condiciones que bloquean el piloto

- Pérdida o duplicación de emergencias durante desconexión/reconexión.
- Asignación o cambio de estado por usuario sin permiso o sin trazabilidad.
- GPS sin hora/precisión/antigüedad o presentación engañosa de una ubicación vieja como actual.
- Acceso indebido a evidencia, datos personales o expedientes de otra unidad/rol.
- Backup no restaurable, claves/secrets de prueba expuestos o vulnerabilidad crítica abierta.
- Ausencia de autorización institucional, consentimiento y protocolo de tratamiento de datos.

## Lo que este bloque NO certifica

Los tests de contrato y análisis estático no sustituyen pruebas de integración con Firebase, Socket.IO, SQLite real, dispositivos físicos, push notifications, mapas ni validación institucional/legal. La recomendación usa distancia geodésica en línea recta; no debe presentarse como ETA ni como ruta vial. No se declara listo para producción por superar estos tests.
