# Conciliación de versiones: outbox ciudadano y fuente 11.2 — 2026-12-20

## Hallazgo de conciliación

Hay dos estados documentales distintos:

- El informe de unificación privada del 20/12 describe que la cola ciudadana conserva la última ubicación por cuenta e incidente, usa un identificador nuevo para evitar que un ACK antiguo elimine una actualización posterior y mantiene pendientes heredados sin dueño sin reenviarlos bajo otra cuenta. También advierte que la serialización SharedPreferences es por isolate y que falta probar concurrencia fondo/primer plano.
- El código inspeccionado en la rama `integration/unification-audit-2026-12-20`, archivo `mobile/panic_button_flutter-master/lib/services/storage_service.dart`, todavía declara una única clave `pending_critical_messages` y sus sobres no incorporan `ownerUid` ni `serverScope`.

Por tanto, la corrección descrita en el informe no está demostrada en el árbol de código de la rama auditada. Tampoco debe concluirse que no exista en una fuente posterior no incorporada.

## Evidencia y límites

- El informe privado menciona un paquete 11.2 con SHA-256 `7fbf3e9c3938ac8e2cb90c035d2989f73a6bb82ffbd6656aa6b79ef26c6393db`, pero ese artefacto no está disponible en el conjunto de archivos accesibles para esta revisión.
- El ZIP `DOC-20261220-WA0021.zip` es una fuente anterior y no equivale al paquete 11.2.
- No se deben mezclar ni sobrescribir archivos de la rama con una implementación supuesta a partir de un informe.
- Las cifras de pruebas del informe 11.2 son resultados reportados; no se reproducen ni se atribuyen a la rama auditada.

## Decisión técnica

1. Mantener el código actual sin una reescritura parcial del outbox hasta disponer de la fuente exacta de 11.2 o de los archivos de implementación correspondientes.
2. Comparar hashes y diffs de los archivos ciudadanos relacionados con outbox, auth, conectividad, segundo plano y tests entre ZIP, rama GitHub y 11.2.
3. Adoptar la implementación más completa solo después de revisar contratos, dependencias y consumidores.
4. Confirmar mediante pruebas que el aislamiento es por UID + servidor + incidente; que el ACK identifica la versión del mensaje; y que logout/reconexión fondo-primer plano no reatribuyen eventos.
5. Mantener main y la rama histórica intactas; PR #1 sigue como borrador y no se fusiona durante esta auditoría.

## Siguiente paso requerido

Recuperar el archivo/paquete 11.2 original o exportar los archivos fuente y pruebas pertinentes desde el entorno donde se generó. No hacen falta contraseñas ni tokens. Si se entrega el ZIP, validar su SHA-256 antes de extraerlo y compararlo archivo por archivo.
