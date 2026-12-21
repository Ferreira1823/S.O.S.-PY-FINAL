# Auditoría del bloque backend/dashboard recuperado del ZIP — 2026-12-20

## Alcance

Se revisó el bloque `dashboard/emergency-dashboard-master` del archivo `DOC-20261220-WA0021.zip` sin copiarlo sobre el repositorio. La rama de auditoría contiene los cambios Flutter y los documentos del Plan Maestro, pero no contiene todavía este backend/dashboard; por eso la integración debe hacerse como incorporación de un módulo nuevo, no como actualización ciega de archivos existentes.

## Validación reproducida en el ZIP

- 19/19 pruebas Node de `tests/*.test.js`: PASS.
- 10/10 pruebas SQLite (`tests/*sqlite_test.py` y `tests/sqlite_integrity_test.py`): PASS.
- Estas pruebas se ejecutaron directamente desde el ZIP extraído.
- No equivalen a CI en GitHub ni a una prueba de despliegue.
- No se ejecutó build de React/TypeScript ni prueba E2E del navegador en esta fase.

## Controles revisados

1. **Identidad móvil:** `mobile_auth.js` valida que el Firebase ID token sea una cadena con longitud acotada, llama a `verifyIdToken(token, true)` para comprobar revocación y deriva el UID del token verificado; no confía en un UID declarado por el cliente.
2. **Separación de rutas:** `api_route_auth.js` excluye rutas móviles y el ticket de vista previa de evidencias del middleware HMAC del dashboard porque cada una tiene autenticación propia. Las pruebas comprueban límites de prefijo para evitar excepciones como `/police/mobileevil`.
3. **Evidencias ciudadanas:** la ruta requiere identidad Firebase, verifica propiedad del expediente, consentimiento explícito, MIME/modo, identificadores, fechas y límites de tamaño; transmite a un archivo temporal con límite de bytes, calcula SHA-256 y usa almacenamiento privado por UID/emergencia.
4. **Autorización dashboard:** los mensajes WebSocket se cruzan con una matriz RBAC y los roles se consultan de nuevo desde la base al recibir mensajes.
5. **Orden de mensajes móviles:** existe una cola por socket y una prueba que verifica persistencia del SOS antes de procesar la ubicación posterior.

## Riesgos y trabajo pendiente antes de importar

- Ejecutar pruebas HTTP reales de las rutas móviles, incluidas identidad ausente, token revocado, UID ajeno, emergencia ajena, consentimiento ausente, MIME incompatible, tamaño excesivo y desconexión durante la carga.
- Probar concurrencia de cargas con el mismo `clientEvidenceId`: la base declara unicidad, pero la ruta puede responder error transitorio a la solicitud perdedora de la carrera; el cliente debe reintentar y la API debería normalizar la respuesta idempotente.
- Verificar despliegue multi-instancia para límites de tasa y colas en memoria; no asumir que el estado local coordina varios procesos.
- Revisar configuración real de `EVIDENCE_STORAGE_DIR`, permisos del volumen, copias de seguridad, retención, cifrado en reposo y restauración.
- Revisar todas las rutas y handlers WebSocket contra la matriz de permisos; los tests estáticos actuales no sustituyen una prueba de autorización dinámica por rol.
- Revisar dependencias, variables de entorno y secretos antes de importar. No copiar archivos `.env`, credenciales Firebase, bases SQLite, evidencias ni artefactos privados.
- Completar build React/TypeScript, pruebas de integración y E2E en un runner funcional.

## Decisión de integración

**APTO PARA CONTINUAR AUDITORÍA; NO APTO AÚN PARA DECLARAR INTEGRACIÓN O PRODUCCIÓN.**

El bloque del ZIP contiene controles y pruebas valiosos y sus pruebas unitarias disponibles pasan. Se mantiene fuera de la rama hasta resolver la importación selectiva, completar la revisión de configuración/dependencias y ejecutar pruebas integradas. No se altera `main` ni se fusiona la PR.


## Hallazgo crítico adicional — aislamiento de identidad en la app ciudadana

La revisión cruzada de `mobile/panic_button_flutter-master/lib/services/storage_service.dart`, `auth_service.dart`, `connectivity_service.dart`, `background_service.dart` y el manejador móvil del backend detectó un riesgo de atribución entre cuentas:

- La cola SOS ciudadana usa una única clave global de SharedPreferences (`pending_critical_messages`), sin ámbito por UID Firebase ni servidor.
- `AuthService.logout()` llama a `clearUserData()`, pero esa rutina no elimina ni pone en cuarentena la cola pendiente.
- Al reconectar, `ConnectivityService` vacía esa cola usando el socket autenticado actual. En el backend, `handleMobileMessage` asigna `ownerUid` a partir del UID del token de la conexión, no de una identidad histórica del evento.
- Por tanto, un SOS pendiente de la cuenta A podría ser transmitido después de iniciar sesión con la cuenta B y quedar atribuido a B. Esto puede generar una falsa atribución de una emergencia y exponer metadatos de otra cuenta.
- Los registros de evidencias locales también incluyen `userUid`, pero el listado local no filtra por UID y `clearUserData()` no los elimina; se requiere aislamiento visual y operativo por propietario, sin borrar evidencia pendiente de forma automática.

### Corrección obligatoria antes de integrar/publicar

1. Segregar el outbox ciudadano por combinación de UID Firebase y servidor, y comprobar el UID actual antes de cada envío.
2. Mantener la clave heredada global v1 en cuarentena: no reasignar sus eventos automáticamente a la primera cuenta que inicie sesión.
3. Al cerrar sesión, detener/desconectar el transporte y evitar todo flush; conservar los eventos sin atribuir hasta recuperar su propietario legítimo.
4. Segregar el estado de emergencia activa y las evidencias locales por UID; filtrar los registros mostrados y las acciones de carga por el propietario.
5. Agregar pruebas de cambio de cuenta offline/online: A encola SOS sin red, cierra sesión, B inicia sesión y no debe enviar ni ver la cola de A; A puede recuperar únicamente su propia cola.
6. Verificar que el backend siempre derive el propietario de la sesión autenticada y rechace cualquier intento de usar un UID suministrado por el cliente como autoridad.

**Severidad: BLOQUEANTE para integrar el flujo móvil ciudadano multiusuario.** La validación 19/19 Node y 10/10 SQLite corresponde al ZIP y no cubre este escenario de cambio de cuenta; las pruebas de orden SOS/ubicación existentes tampoco prueban aislamiento de identidad.
