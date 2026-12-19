# S.O.S PY FINAL — JORGE FERREIRA
## Informe de avance técnico — Componente 3: aplicación móvil policial

**Fecha:** 19-12-2026  
**Componente:** app móvil Android para agentes/unidades policiales.  
**Estado:** flujo operativo ampliado y backend de finalización incorporado a la copia integrada. No se declara terminado: falta `flutter pub get`, análisis Dart, pruebas Flutter, APK y validación en equipos reales con Firebase institucional.

## 1. Funcionalidades de base

- Inicio de sesión Firebase para agentes cuyo UID ya está vinculado a una unidad por el administrador.
- Consulta de unidad y asignaciones activas.
- Confirmación de recepción de asignación.
- Estados operativos «en camino» y «en el lugar».
- Envío manual de ubicación GPS.
- Seguimiento Android en segundo plano mediante servicio foreground con notificación persistente.
- Notificaciones FCM y canal Socket.IO `/police`, con consulta periódica como respaldo.
- Cola cifrada local de acciones y ubicación para reintentos.
- Apertura de navegación hacia las coordenadas de la emergencia.

## 2. Desarrollo aplicado en la app policial

1. **Política de servidor:** se centralizó la validación de URL. HTTPS es obligatorio para servidores remotos; HTTP solo se permite en localhost, emulador y rangos privados de desarrollo. Se rechazan credenciales embebidas, query strings, fragmentos y rutas adicionales.
2. **Cola por agente:** la cola segura utiliza una clave separada por UID, evitando mezclar acciones de distintos agentes en un mismo dispositivo y conservando los pendientes del agente anterior si se cambia de cuenta.
3. **Límite de cola:** se limita a 100 acciones pendientes; las ubicaciones se coalescen para conservar la última ubicación disponible en lugar de acumular puntos antiguos.
4. **Seguimiento en segundo plano:** el servicio foreground incorpora la última posición a la cola cifrada y procesa también acciones pendientes; si el servidor no está disponible, conserva y reintenta.
5. **Autorización revocada:** una respuesta 401/403 detiene el seguimiento, elimina el token FCM local y cierra la sesión institucional.
6. **Sesión y asignaciones:** no se permite cerrar sesión si no se pudo confirmar el estado del móvil o si existen asignaciones en estado `assigned`, `en_route` o `on_scene`.
7. **FCM al salir:** se elimina el token FCM local al cerrar sesión para evitar que el dispositivo continúe recibiendo notificaciones dirigidas al agente anterior.
8. **Tiempo real:** se mejoró el ciclo de reconexión Socket.IO; al desconectarse o agotarse los reintentos se libera el socket anterior y se permite una nueva conexión con token actualizado.
9. **Navegación:** se implementó la apertura de Google Maps con destino de emergencia; se informa al agente si no se puede abrir.
10. **Finalización de atención:** se agregó un diálogo de cierre con desenlace (`attended`, `false_alarm`, `transferred`, `other`) y observaciones. Para «otro» las observaciones son obligatorias.
11. **Interfaz y operación:** se eliminó una duplicación visual de dirección y se actualizó la documentación de estado Android.
12. **Plataforma:** se aclara que este componente es Android-only en esta entrega; no existe todavía estructura iOS validada.

## 3. Backend añadido para completar asignaciones

Se añadió `POST /api/police/mobile/assignments/:id/complete`, protegido por `requirePoliceAgent`.

- Solo permite completar una asignación perteneciente a la unidad autenticada.
- Solo acepta una asignación en estado `on_scene`.
- Valida desenlace, longitud de observaciones e identificador idempotente del cliente.
- Actualiza la asignación a `completed`, registra `released_at` y devuelve la unidad a `available` dentro de una transacción `BEGIN IMMEDIATE`.
- Inserta un evento `police_assignment_completed` en el historial de emergencia con actor, hora, desenlace y observaciones.
- Acepta reintentos idempotentes cuando la asignación ya se completó.
- Emite actualización de asignación y refresca el estado de unidades para el dashboard.

La política de validación se aisló en `police_completion_policy.js` y se cubrió con `tests/police_completion_policy.test.js`.

## 4. Preparación de compilación y CI

Se detectó que tanto la app ciudadana como la app policial carecen de los archivos Gradle Wrapper (`gradlew`, `gradlew.bat`, `gradle-wrapper.jar`). Se añadió:

- `scripts/bootstrap-flutter-android.sh`, que genera el wrapper usando Gradle 8.14 instalado.
- Workflow `.github/workflows/sospy-mobile-ci.yml` para ambas apps: `flutter pub get`, `flutter analyze`, `flutter test`, generación del wrapper faltante, `flutter build apk --debug` y carga del APK como artefacto de GitHub Actions.

El workflow aún no se ejecutó porque el código completo no está publicado en el repositorio y este entorno no tiene Flutter/Dart.

## 5. Pruebas ejecutadas

- Sintaxis Node del backend: PASS.
- Pruebas unitarias Node: 20/20 PASS, incluyendo la política de cierre policial.
- Pruebas SQLite aisladas e integración relacional: 10/10 PASS.
- Escenario SQLite de finalización: PASS; verifica transición `on_scene` → `completed`, liberación de unidad, registro de evento e idempotencia.
- YAML de `pubspec.yaml` y workflow: PASS.
- XML de `AndroidManifest.xml`: PASS.
- Comprobaciones estáticas de URL segura, cola por UID, ubicación en cola cifrada, bloqueo de logout, finalización, navegación, autorización revocada y ausencia de secretos: PASS.
- **Flutter analyze/test/APK: NO EJECUTADOS**, porque Flutter y Dart SDK no están instalados.

La prueba SQLite de finalización valida el escenario transaccional equivalente; no sustituye una prueba de integración del método Node con la base de datos real.

## 6. Configuración institucional pendiente

- Package ID provisional: `com.sospy.police_response`.
- No se incluye `google-services.json` para esta app. No se copió la configuración de la app ciudadana.
- Se debe registrar el package ID definitivo en Firebase y obtener su archivo cliente específico.
- El login Firebase requiere esa configuración para funcionar en un dispositivo real.
- No se incluyen cuentas de servicio, claves privadas, keystores ni archivos `.env`.
- No existe proyecto iOS en esta entrega.

## 7. Pendientes para completar el componente

1. Ejecutar Flutter/Dart y regenerar dependencias.
2. Generar wrapper Gradle y compilar APK debug.
3. Resolver errores de análisis, plugins y build que revele CI.
4. Registrar Firebase institucional y vincular UID de agentes con unidades autorizadas.
5. Probar FCM, Socket.IO, renovación de token, autorización revocada y reconexión en dispositivos Android.
6. Probar permisos «Permitir siempre», ubicación con pantalla bloqueada, restricciones de batería y fabricantes Android.
7. Probar cola offline, cambio de agente, reintentos, duplicados e idempotencia con backend real.
8. Probar el flujo completo: asignación → recibido → en camino → en el lugar → cierre → unidad disponible → actualización 911.
9. Revisar retención de ubicaciones, auditoría de observaciones y política de uso del dispositivo durante el turno.

## 8. Conclusión

El componente policial ya incorpora un flujo más completo: asignación, navegación, seguimiento con cola offline, reconexión, control de sesión y cierre formal de atención. El backend permite registrar el desenlace de forma transaccional e idempotente y liberar la unidad.

**No se declara listo para operación policial real ni terminado.** Faltan Firebase institucional, compilación, pruebas físicas y validación operacional. El siguiente hito es ejecutar CI y generar el primer APK debug verificable.