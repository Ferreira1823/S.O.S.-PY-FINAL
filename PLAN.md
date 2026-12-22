# PLAN DE CONTINUIDAD — S.O.S.PY

**Corte:** 21/12/2026  
**Objetivo de referencia:** piloto controlado el 15/01/2027 (no equivale a declarar el sistema 100 % terminado).  
**Repositorio:** `Ferreira1823/S.O.S.-PY-FINAL`  
**Rama activa:** `integration/backend-monitoring-e2e-2026-12-21`  
**PR #1 → PR #2:** secuencia de integración (44 + 60 commits); ambas siguen en borrador, sin merge. **PR #3/#4:** documentación/auditoría aisladas. **PR #5:** cambio de titularidad conciliado en la rama activa; PR original sigue en borrador y su diff debe revisarse para cierre/supersesión.

## Estado confirmado

- `main` permanece intacta; no hubo merge ni despliegue.
- La rama de integración contiene avances en autenticación, almacenamiento local, outbox SOS particionada por UID/servidor, servicios de emergencia y componentes base.
- `panic_button_flutter-master.zip` está disponible en la Biblioteca; integridad ZIP PASS, 282 entradas, SHA-256 `321bef363328dd346e78c6b03fd933692ea2f98108f7311918a92c9b45c96f76`.

## Iteración completada: perfil ciudadano

- Restaurado y adaptado `mobile/panic_button_flutter-master/lib/screens/profile_screen.dart`.
- Agregados tests widget para defaults sin datos ficticios y guardado local con consentimiento médico desactivado.
- Se preservan datos preexistentes del perfil y se evita enviar rutas locales de imagen a Firestore.
- Commits publicados: `81f28c73df650ded63fd227c8bee31e824e25dfa`, `3135a0dfb1d460103628888637050a595c115ae4`.
- **Validación Flutter:** pendiente. No hay SDK local y no se reporta test/build PASS.

## Iteración completada: StatusCard

- Restaurado `mobile/panic_button_flutter-master/lib/widgets/status_card.dart` como componente autónomo.
- Adaptado a las APIs vigentes de `PermissionService`, `StorageService` y `ConnectivityService` verificadas en la rama.
- Eliminada la navegación hacia `PermissionSettingsScreen`, que todavía no existe en la rama y habría dejado un import roto.
- Agregadas comprobaciones de `mounted` antes de actualizar estado tras operaciones asíncronas.
- Commit publicado: `da0c81057c57227431fa5d1354b94342194eb9d0`.
- Validación estructural por lectura posterior del archivo: confirmado que no importa la pantalla ausente, conserva el stream de conectividad y protege actualizaciones asíncronas con `mounted`.
- **No ejecutado:** `flutter analyze` ni `flutter test`; sigue faltando el SDK.

## Iteración de inspección: PanicHomeScreen

- Revisado el archivo original `lib/screens/panic_home_screen.dart` (18.475 bytes).
- No se publicó porque la rama carece de dependencias directas y transitivas importantes: EmergencyActiveScreen, HistoryScreen, StatusCard (ahora restaurado), CommandCenterDrawer y SecurityPinModal, además de otras pantallas enlazadas.
- Copiar únicamente PanicHomeScreen provocaría imports no resueltos. Copiar todos los módulos sin conciliar servicios actuales podría revertir correcciones de seguridad y outbox.
- Resultado: se mantiene el bloqueo hasta recuperar dependencias compatibles.

## Iteración completada: reintento de evidencias por titular (conciliación PR #5)

- Se integró en la rama activa la corrección de PR #5; no se fusionó la PR ni se tocó `main`.
- `canPromptEvidenceForUser` limita la cola de pendientes al UID propietario y solo muestra consentimientos pendientes o reintentos fallidos.
- Los bloqueos por cambio de cuenta conservan el consentimiento/estado previo y registran el motivo/fecha, evitando que otra cuenta consuma el turno.
- Se revalida el UID después de renovar el Firebase ID token.
- Se ampliaron pruebas para titular correcto/incorrecto, reintento consentido y estados rechazado/subido.
- Commits publicados: `50c31dcbe3a803e02d70bac2a4a65736cb81ebee`, `6d8956d2d7333b707e0766357c17c319ac9adbd3`, `9e72766b5dbca16a1b9412a4d2f16b7f96863ac6`.
- **Validación Flutter:** pendiente por falta de SDK; no se declara PASS.

## Conciliación de ramas confirmada

- PR #1 (`integration/unification-audit-2026-12-20`) desciende de `integration/source-import-2026-12-19` por 44 commits.
- PR #2 (`integration/backend-monitoring-e2e-2026-12-21`) desciende de la cabeza de PR #1 por 60 commits.
- PR #3 y #4 agregan un documento cada una; no duplican código de aplicación.
- PR #5 comparte tres archivos de evidencias con la línea de integración; su corrección se aplicó sobre la cabeza actual. La PR original permanece abierta en borrador y no debe fusionarse a ciegas.
- No se fusionó ninguna PR ni se modificó `main`.

## Iteración completada: pantalla de permisos del dispositivo

- Restaurada/adaptada `mobile/panic_button_flutter-master/lib/screens/permission_settings_screen.dart`.
- La pantalla consulta y permite solicitar ubicación y notificaciones; en Android muestra además exclusión de optimización de batería y acceso de accesibilidad para botones físicos.
- Se retiraron acciones heredadas no soportadas por los servicios actuales (solicitud de SMS y permiso de superposición); no se inventaron métodos ni se añadieron dependencias.
- Se corrigió el guardado de conectividad Firebase para esperar la operación asíncrona y evitar actualizaciones de estado tras desmontar el widget.
- Commit publicado: `69ed326b6686987137189ac8612057f6c7e4974e`.
- **Pendiente:** `flutter analyze`, pruebas widget y build Android; Flutter/Dart SDK no está instalado.

## Iteración completada: contactos de emergencia

- Restaurada `contacts_screen.dart` y adaptada a las APIs presentes en la rama.
- Importación desde agenda con permiso explícito, alta manual, listado y eliminación; persistencia local en `StorageService` y sincronización Firestore con `SetOptions(merge: true)`.
- La prueba de aviso usa `isTest: true`, no afirma enviar SMS y no usa coordenadas ficticias 0,0.
- Se verifica el ciclo de vida del widget y se liberan controladores.
- Dependencias comprobadas: `flutter_contacts`, `permission_handler`, `cloud_firestore`, `firebase_auth` y `geolocator`.
- Commit publicado: `adc50a36dfb806493e1a6c56907347aeaa78eab1`.
- Validación estática de imports y firmas: PASS. **No ejecutado:** `flutter analyze`, `flutter test` ni build Android.

## Iteración completada: historial de alertas y detalle

- Restauradas `history_screen.dart` y `history_detail_screen.dart`.
- El historial filtra por `userId == FirebaseAuth.currentUser.uid`; el detalle usa `GeoPoint` real y no coordenadas 0,0.
- Se manejan sesión ausente, carga, colección vacía y errores de Firestore.
- Commits: `4a22008bba8eb47ab4257bffbfa2da0c1788e50a` y `44a802af48a7a8e5e0b03c6f513636788b8f19a4`.
- No se ejecutaron `flutter analyze`, `flutter test` ni build.

## Iteración completada: seguimiento GPS en vivo

- Restaurada `tracking_settings_screen.dart` y adaptada a `LocationService`, `ConnectivityService` y `HomeController`.
- El stream GPS usa la configuración multiplataforma del servicio existente. Se cancelan suscripciones y se protegen actualizaciones con `mounted`.
- La solicitud de refuerzos valida ID de emergencia y conexión antes de emitir.
- Commit: `3671b0302a4461b9ae446f4a578e23cc84fc9906`.
- Validación estática de imports/firmas: PASS. No se ejecutaron tests/analyze/build por falta del SDK.

## Inspección de EmergencyActiveScreen — bloqueada por autenticación de cierre

- La pantalla fuente requiere `SecurityPinModal`; la rama todavía no contiene ese modal ni el flujo de configuración de PIN.
- `StorageService.securityCode` conserva el fallback inseguro `1234`.
- Los ZIP auditados contienen PIN de cuatro dígitos en SharedPreferences, no la implementación segura de seis dígitos declarada en el informe histórico.
- No se integró la pantalla ni el modal para no exponer el cierre SOS.

## Reconstrucción de PIN autorizada — 21/12/2026

- El usuario autorizó explícitamente reconstruir el flujo de PIN de seis dígitos y almacenamiento seguro como implementación nueva, no como recuperación del código histórico.
- Tarea atómica en curso: almacenamiento seguro y migración del PIN en StorageService, con pruebas unitarias; las pantallas quedan para iteraciones posteriores.
- Inspección de rama: `pubspec.yaml` declara Dart `^3.11.1` y `flutter_launcher_icons.min_sdk_android: 21`; la carpeta Android nativa no está presente en el repositorio (la consulta de `mobile/panic_button_flutter-master/android` devuelve 404).
- Decisión de producto: el usuario aprobó Android API 24 como mínimo. Se selecciona flutter_secure_storage 11.2.0 (requiere API 24). El minSdk efectivo sigue sin poder verificarse ni fijarse porque el proyecto Android nativo no está versionado en esta rama; ver B-2026-12-21-07.
- Política implementada en StorageService: no hay PIN predeterminado; solo se acepta un PIN nuevo de seis dígitos; el PIN heredado se migra a una clave segura separada y no se devuelve como PIN válido. La copia en texto plano se elimina únicamente después de verificar la escritura segura. La prueba de migración fallida conserva el valor heredado.

## Hitos para el piloto controlado — 15/01/2027

1. **App ciudadana:** registro/login, perfil, contactos, permisos, activación SOS, GPS, seguimiento, refuerzo, cancelación/cierre e historial.
2. **Backend y datos:** persistencia, deduplicación, ACK/outbox, titularidad UID, auditoría, validación de evidencias y manejo de fallos de red.
3. **Centro de monitoreo:** recepción de alertas, mapa, estados, asignación, notificaciones y cierre trazable.
4. **App policial:** recepción/asignación, navegación, actualización de estado y confirmación de atención.
5. **Pruebas E2E:** ciudadano → backend → monitoreo → móvil policial → cierre; escenarios offline, permisos denegados, duplicados y reconexión.
6. **Operación piloto:** seguridad, privacidad/consentimiento, respaldo, monitoreo, responsables, protocolo de incidentes y aceptación institucional.

## Bloqueos y puertas de calidad

- Flutter/Dart SDK y runners de CI para `flutter test`, `flutter analyze`, builds Android/iOS.
- Configuración Firebase real por plataforma; no inventar credenciales.
- Conciliar PR #5 con la cabeza actual de PR #2 antes de fusionar.
- Validar build React/TypeScript, backend Node/SQLite y staging Firebase.
- Probar el circuito E2E con datos de prueba y dispositivos reales.
- No declarar conexión institucional a 911/CCTV ni autorización de piloto sin acuerdos y pruebas.

## Reglas de ejecución

- Una tarea atómica por iteración: código + prueba/validación mínima + actualización de este plan y `BLOQUEOS.md`.
- Publicar bloques en la rama activa; mantener PRs en borrador y `main` sin merge/despliegue hasta autorización expresa.


## Preparación de agentes especializados — 21/12/2026

- Se añadieron instrucciones persistentes de repositorio en `.github/copilot-instructions.md` con protocolo de iteración, fuentes de verdad, validación y salvaguardas de seguridad.
- Se definieron seis perfiles compatibles con el formato de agentes personalizados de GitHub Copilot en `.github/agents/*.agent.md`: Flutter Architect, Dart QA Engineer, Firebase Security Engineer, Mobile Security Engineer, Flutter Integration Engineer y Accessibility Auditor.
- Los perfiles son configuraciones disponibles para clientes compatibles; su presencia en GitHub no inicia agentes autónomos ni concede una suscripción. El uso de Copilot cloud agent depende de la elegibilidad/plan de la cuenta.
- No se instalaron skills de terceros ni se modificó código de producto en esta iteración. La incorporación de skills oficiales se mantiene como tarea separada.
- No se ejecutaron tests ni builds: este bloque solo incorpora configuración documental.
- **Siguiente tarea:** resolver la decisión de compatibilidad Android API 24 ya propuesta para continuar con almacenamiento seguro del PIN; confirmar el minSdk efectivo en el proyecto nativo cuando esté disponible.


## Iteración implementada: almacenamiento seguro del PIN — 21/12/2026

- Añadida la dependencia flutter_secure_storage: ^11.2.0 (línea 11: Android API 24 mínimo).
- StorageService guarda PIN nuevo solo en almacenamiento seguro, exige seis dígitos y verifica lectura posterior a la escritura.
- La migración coloca el PIN antiguo en una clave segura separada; no lo expone como PIN de cierre. La copia en texto plano se elimina únicamente tras confirmar el valor migrado.
- Se añadió prueba unitaria con adaptador falso para ausencia de PIN por defecto, migración, fallo de migración, validación de seis dígitos y reemplazo del PIN heredado.
- No se cambió main ni se integraron pantallas en esta tarea.
- Validación: revisión estructural del diff; flutter test/flutter analyze no ejecutables en este entorno por ausencia del SDK. El workflow GitHub Actions #324 se reintentó (attempt 2), pero los jobs Linux volvieron a terminar con runner_id=0 y sin steps; el job macOS también falló sin asignar runner. No hay ejecución de pruebas/build ni logs recuperables. No hay evidencia para atribuirlo a un error del código. No se declara PASS de ejecución.
- Pendiente: flutter pub get y ejecutar flutter test test/services/storage_service_pin_test.dart, flutter analyze y build Android en runner con Flutter; verificar/fijar minSdk = 24 cuando se incorpore el proyecto Android nativo.


## Revisión de GitHub Actions desde móvil — 21/12/2026

- El propietario confirmó en Settings → Actions → General que «Permitir todas las acciones y flujos de trabajo reutilizables» está seleccionado.
- Settings → Actions → Runners muestra que no hay runners self-hosted configurados. Esto es compatible con el uso de runners GitHub-hosted (`ubuntu-latest`/`macos-latest`) y no requiere registrar máquinas propias.
- El run #324, attempt 2, sigue fallido en cuatro jobs con `runner_id=0` y `steps=[]`; no se ejecutaron pruebas ni compilaciones. La ausencia de self-hosted runners no explica por sí sola este resultado.
- No se ha determinado la causa raíz del fallo de inicio/asignación de jobs. No se repetirán reintentos ciegos ni se contratarán servicios. Se mantiene bloqueada la validación de PIN hasta disponer de una ejecución real.
- El workflow `verify.yml` ejecuta analyze/test en la app ciudadana, pero el build Android actual corresponde a la app policial. La incorporación del scaffold Android ciudadano y su job de APK queda para una iteración posterior a la validación de StorageService.


## Reintento controlado de GitHub-hosted runners — workflow #334 (21/12/2026)

- Se revisó `.github/workflows/verify.yml`: usa `ubuntu-latest` y `macos-latest`; los runners self-hosted no son necesarios.
- GitHub Status no reporta incidente de Actions para el 21/12/2026, pero el estado público no garantiza disponibilidad específica para esta cuenta.
- Se reintentaron los jobs fallidos del run #334 (attempt 2). En el último sondeo, el job macOS volvió a fallar sin runner (`runner_id=0`, cero steps); backend, Flutter estático y Android policial seguían en cola sin runner asignado. No se ejecutaron pruebas, analyze ni builds.
- No se declara runner restablecido ni validaciones aprobadas. No se harán reintentos repetitivos sin cambio de estado.
- La siguiente acción técnica queda bloqueada por la asignación de runners GitHub-hosted. Cuando arranque `flutter-static-validation`, verificar explícitamente las cinco pruebas de `test/services/storage_service_pin_test.dart`, `flutter analyze` y backend. Luego, en iteración separada, añadir scaffold Android ciudadano (minSdk 24) y job de APK ciudadano.


## Diagnóstico de runners — seguimiento workflow #335 (21/12/2026)

- El run #335, generado por el commit documental `cd2d41c2e70be293d28f1bb505459221057367f3`, terminó con los cuatro jobs en `failure`, todos con `runner_id=0` y cero steps. Ninguna validación llegó a ejecutarse.
- GitHub Status muestra Actions operativo y sin incidente general publicado el 21/12/2026. La causa específica de aprovisionamiento para este repositorio sigue sin determinarse.
- No se cambia el workflow ni se añaden runners self-hosted: el pipeline usa runners GitHub-hosted y no hay evidencia de error en los pasos de ejecución porque no hubo pasos.
- Se mantiene bloqueada la puerta de calidad: cinco pruebas PIN, `flutter analyze` y backend/database no ejecutados. No avanzar al scaffold APK ciudadano hasta validar StorageService y obtener una ejecución CI real.
- Próximo requisito para resolver la causa raíz: obtener detalle de límites/restricciones de Actions de la cuenta o confirmación de GitHub Support; no realizar reintentos ciegos.


## Bloqueo persistente de aprovisionamiento — workflows #338–#340 (21/12/2026)

- Se verificaron los cuatro jobs de cada uno de los runs #338, #339 y #340: todos `failure`, `runner_id=0`, `steps=[]`. Ningún comando de validación llegó a ejecutarse.
- La página oficial GitHub Status reporta Actions operativo y ningún incidente para el 21/12/2026. No descarta un problema de cuenta, límites o aprovisionamiento específico del repositorio.
- Las herramientas disponibles no tienen permisos para administrar billing/limits o abrir tickets de GitHub Support. No se cambia YAML ni se repiten reintentos ciegos.
- Bloqueo externo: el propietario debe pedir a GitHub Support que investigue los runs #338–#340 y la asignación de GitHub-hosted runners `ubuntu-latest`/`macos-latest` con `runner_id=0` y cero steps. No compartir secretos ni tokens.
- Calidad: cinco tests PIN, `flutter analyze`, backend/database y build siguen SIN EJECUTAR. Mantener el scaffold Android ciudadano detrás de esta puerta de validación.


## Verificación adicional directa de GitHub Actions — runs #342–#343 (21/12/2026)

- Se consultó directamente la API de GitHub para los dos runs más recientes del workflow: #342 (push, ID 50904013367) y #343 (pull_request, ID 50904016686), ambos sobre commit `f483c7b5671cdda0139b4edf6a224c062987ab9d`.
- Los ocho jobs (cuatro por run) terminaron `failure`; la respuesta REST confirma `runner_id=0`, `runner_name=""` y `steps=[]` en cada job. Labels solicitados: `ubuntu-latest` y `macos-latest`.
- Los logs de los cuatro jobs de #343 devolvieron 404 `BlobNotFound`, consistente con que no hay logs de ejecución disponibles. No se ejecutaron tests, analyze, backend ni builds.
- Esta comprobación no encuentra un fallo en los pasos del workflow: los jobs no llegaron a ejecutar ningún step. Tampoco expone una configuración administrativa que pueda corregirse mediante el repositorio.
- **Decisión:** no volver a disparar workflows documentales ni reintentar jobs en bucle. Se mantiene el bloqueo externo de asignación GitHub-hosted y la puerta de calidad cerrada hasta evidencia de aprovisionamiento funcional o respuesta de soporte.


## Iteración implementada: pantalla de configuración — 21/12/2026

- Añadida `mobile/panic_button_flutter-master/lib/screens/settings_screen.dart` como punto de navegación hacia seis pantallas ya existentes: perfil, contactos, historial, permisos, seguimiento GPS y acerca de S.O.S.PY.
- No se copiaron los interruptores mock del ZIP original, porque no persistían preferencias ni controlaban servicios reales.
- Se excluyeron deliberadamente los accesos a Código de Seguridad y Conexión Dashboard: el flujo de PIN sigue detrás de la validación de StorageService y la configuración del dashboard requiere revisar el tratamiento del token antes de exponerla.
- Añadido `test/screens/settings_screen_test.dart` para verificar destinos publicados y navegación a AboutScreen. Se ajustó la prueba para no depender de `pumpAndSettle` con el fondo animado.
- Commits publicados: `2b95bc4df38e8ceff4aa4e9032af48100a2fec42`, `c78ffc788055370ce03c7089755d0261c10fac48`, `ae0054c815fcc19655a10a7422784e2637aca21b`.
- Validación: revisión posterior de los dos archivos desde GitHub y comprobación de imports/rutas contra archivos existentes. **No ejecutado:** Flutter tests ni `flutter analyze`; el SDK local no está disponible y el bloqueo de runners permanece. No se declara PASS de ejecución.
- **Próxima tarea:** inspeccionar el flujo de configuración del Dashboard y su token de acceso para diseñar una integración compatible con la autenticación Firebase vigente, sin reintroducir credenciales en texto plano.


### Seguimiento confirmado — workflow #354 (22/12/2026 UTC)

- Run ID: `50905961582`, commit `e94e6fb89807d5e204cb94536daa73c32ba88307`, intento 3.
- Consulta actual de jobs: los cuatro (`backend-and-database`, `flutter-static-validation`, `police-android-debug-build`, `police-ios-no-codesign-build`) terminaron `failure`.
- La respuesta disponible devuelve `steps=null` y `logs_url=null` para los cuatro jobs. La descarga de logs ya había respondido 404 BlobNotFound. Esta interfaz no expone en esta respuesta los campos completos de runner; por ello no se vuelve a afirmar un `runner_id=0` para este run sin evidencia visible.
- Resultado: no hay evidencia de que haya arrancado Flutter, Node, SQLite, Gradle o Xcode. Tampoco hay evidencia suficiente para identificar la causa raíz ni para corregirla desde el YAML.
- El workflow mantiene un defecto independiente de disparadores: filtra la rama `integración/**` (con tilde), mientras la rama de integración real es `integration/backend-monitoring-e2e-2026-12-21` (sin tilde). Esto puede impedir disparos por push a la rama real; **no explica** el fallo de jobs del run #354, que se originó por `pull_request`. Se deja para una tarea atómica separada.
- No se inicia otro rerun ni se modifica el workflow en esta iteración. El siguiente paso para resolver el aprovisionamiento requiere investigación de GitHub Support sobre el run #354 y los runs previos #342–#343, con labels `ubuntu-latest`/`macos-latest`, jobs fallidos antes de pasos y ausencia de logs.
- Las herramientas conectadas permiten inspeccionar y reintentar runs, pero no exponen la administración de Actions/billing ni la apertura de casos de soporte. No se puede afirmar que el runner esté reparado desde esta sesión.
- Las pruebas PIN, `flutter analyze`, backend/database y builds siguen sin ejecutar. Mantener cerrada la puerta de calidad hasta obtener un job que arranque y produzca logs.


## Iteración completada: corrección del workflow de integración — 21/12/2026

- Inspeccionado el archivo real `.github/workflows/verify.yml` en la rama activa antes de editar.
- Corregidos los filtros `push.branches` y `pull_request.branches` de `integración/**` a `integration/**`, que ahora coincide con el nombre real de la rama de integración.
- Corregida la opción inexistente `ditto --keyParent` a `ditto --keepParent` en el empaquetado iOS. La documentación de Apple confirma la sintaxis `ditto -c -k --keepParent <PathToDirectory> <PathToZip>`.
- La indentación de los cuatro jobs ya era correcta; se conservó sin cambios.
- Validación realizada: comprobación de sustituciones, ausencia de los valores erróneos y presencia de los dos jobs policiales bajo `jobs:`. No se ejecutó un workflow, build ni test; no se declara validación CI PASS.
- Esta corrección resuelve defectos independientes del workflow, pero **no demuestra que GitHub-hosted runners estén disponibles**. B-2026-12-21-08 continúa ABIERTO.
- Commit del workflow: 0890fce77eb064be259248375de0413ea074b13c.


### Seguimiento posterior a la corrección — workflow #355 (21/12/2026)

- La corrección del workflow se disparó automáticamente por `push` al commit `0890fce77eb064be259248375de0413ea074b13c`; esto confirma que el filtro de rama ya permite iniciar el workflow.
- Run #355, ID `50936349640`: los cuatro jobs (`police-ios-no-codesign-build`, `backend-and-database`, `police-android-debug-build`, `flutter-static-validation`) terminaron `failure`.
- La respuesta disponible no incluye `logs_url` ni `steps` para ninguno de los cuatro jobs. No hay evidencia de que los comandos hayan empezado ni de un error de compilación/test. La respuesta tampoco incluye los campos de runner; no se atribuye una causa concreta.
- Resultado: queda confirmada la corrección del disparador de rama, pero **no** la recuperación de GitHub-hosted runners. B-2026-12-21-08 permanece ABIERTO. No hacer rerun ciego.


## Inspección de configuración del Dashboard y autenticación — 21/12/2026

- Se inspeccionó la rama activa y el ZIP original. La rama no contiene `lib/screens/dashboard_config_screen.dart`; la fuente existe únicamente en `panic_button_flutter-master.zip`.
- La pantalla original lee y guarda `dashboardToken` mediante `StorageService.saveDashboardConfig`. En la fuente heredada, el token se persiste en SharedPreferences sin cifrado.
- El `ConnectivityService` actual no consume ese token: abre Socket.IO en `$currentUrl/mobile` y envía `firebaseIdToken` obtenido de FirebaseAuth mediante `setAuth`.
- La versión de `server.js` del ZIP del Dashboard no contiene referencias a Firebase, JWT, handshake auth ni token. No se puede acreditar que sea compatible con el contrato actual de la app; además, BLOQUEOS.md ya registra que ese entrypoint heredado no debe copiarse por sus problemas de seguridad.
- **Decisión:** no restaurar todavía la pantalla ni reintroducir el token API heredado. No cambiar el almacenamiento hasta definir el contrato real de autenticación del backend que se vaya a integrar.
- **Siguiente tarea:** revisar los módulos backend auxiliares de autenticación/autorización presentes en la rama y establecer el contrato Socket.IO/HTTP compatible con Firebase ID token y roles antes de diseñar la pantalla de configuración.
- Validación: inspección estática de los archivos y fuentes ZIP; no se ejecutaron tests ni builds.


## Auditoría del contrato de autenticación app ciudadana ↔ Dashboard — 21/12/2026

- Se inspeccionaron `mobile_auth.js`, `authz.js`, `api_route_auth.js`, `mobile_message_queue.js`, `evidence_preview_token.js`, sus pruebas disponibles, `package.json` y la estructura completa visible de `dashboard/emergency-dashboard-master`.
- `mobile_auth.js` implementa verificación de Firebase ID tokens con Firebase Admin y revocación (`verifyIdToken(token, true)`); deriva UID/email/exp del token verificado. Admite credenciales de servicio por variable de entorno o Application Default Credentials. No se encontró una prueba `tests/mobile_auth.test.js` en la rama.
- `authz.js` define roles/permisos y mapeo de tipos de mensajes a permisos. La prueba `tests/authz.test.js` valida la matriz en forma aislada, no el enforcement en un servidor real.
- `api_route_auth.js` excluye rutas móviles y de preview del middleware HMAC general, comentando que cada una posee autenticación propia. No se encontró en la rama el servidor/routing que pruebe ese supuesto.
- `mobile_message_queue.js` serializa mensajes por socket; no autentica por sí mismo.
- El cliente Flutter actual conecta a `/mobile` y envía `firebaseIdToken` en Socket.IO `auth`. Contrato previsto: servidor verifica token, fija UID derivado en `socket.data`, y autoriza cada operación usando identidad/rol obtenidos del backend, nunca UID del payload.
- **Hallazgo bloqueante:** el directorio actual no contiene `server.js`, `database.js`, handlers de Socket.IO, rutas HTTP ni frontend del Dashboard; `package.json` declara scripts que dependen de `server.js`, y `verify-backend-acceptance.sh` detiene con NO-GO si faltan `server.js`/ `database.js`. Por ello no se puede demostrar que `mobile_auth.js`, RBAC o los bypass de rutas estén conectados y aplicados.
- **Decisión:** no crear un servidor improvisado ni restaurar el token API heredado. La integración debe incorporar/revisar el backend ejecutable real, cablear Firebase Admin al handshake Socket.IO y a rutas HTTP, resolver roles desde almacenamiento confiable y exigir permisos en cada handler. Las rutas excluidas del HMAC deben demostrar autenticación propia.
- No se ejecutaron pruebas ni builds en esta iteración. La evidencia de pruebas previas de módulos aislados no equivale a una prueba integrada.
- **Siguiente tarea:** recuperar/inspeccionar la fuente maestra del backend ejecutable y su base de datos, comparar con los módulos de política actuales y preparar una integración selectiva sin secretos ni datos operativos.


## Recuperación e inspección de la fuente maestra Dashboard — 21/12/2026

- Recuperado desde Library el archivo existente `emergency-dashboard-master.zip` (7.956.460 bytes); no se solicitó una nueva carga. Se inspeccionó el contenido del ZIP sin extraer ni importar la base SQLite incluida.
- La fuente sí contiene estructura de aplicación ejecutable: `server.js`, `database.js`, `package.json`/lockfile, frontend React en `src/`, recursos `public/`, configuración de despliegue y una suite Playwright más scripts de prueba auxiliares. Se confirma como fuente maestra funcional candidata del Dashboard, no como backend seguro listo para producción.
- Hallazgos críticos en `server.js`: namespaces Socket.IO `/mobile` y `/dashboard` aceptan conexiones sin middleware de autenticación; no se encontró verificación Firebase/JWT/token en handshake; CORS de Socket.IO y Express permite origen `*`; las rutas REST encontradas (`/api/emergencies`, `/api/stats`, analítica/notificaciones) no muestran middleware de autenticación en el archivo inspeccionado.
- `database.js` implementa persistencia SQLite de emergencias, historial de ubicación y notificaciones. El ZIP también contiene `emergencies.db`; queda expresamente excluida de cualquier integración/copia hasta verificar que no contiene datos personales u operativos. No abrir ni publicar sus registros.
- El README documenta un acceso de demostración `admin/admin123`; tratarlo como credencial insegura/de demostración, nunca trasladarla a producción ni reutilizarla.
- El frontend usa Socket.IO namespace `/dashboard`; el servidor original maneja mensajes móviles directamente en `/mobile`. El contrato no coincide con la autenticación Firebase que la app Flutter actual envía en `auth.firebaseIdToken`.
- Comparación con la rama: los módulos actuales `mobile_auth.js`, `authz.js`, `api_route_auth.js`, `mobile_message_queue.js` y `evidence_preview_token.js` son políticas auxiliares, pero el servidor original no las importa ni las aplica. La auditoría previa ya constató que el servidor ejecutable falta en la rama; esta fuente recuperada aporta la base histórica que faltaba, pero no elimina el bloqueo de integración segura.
- Decisión: conservar ZIP como referencia maestra; no copiarlo entero ni reemplazar módulos existentes. Integración selectiva y por etapas, conectando primero verificación Firebase en handshake, identidad derivada de claims, resolución de roles desde almacenamiento confiable y enforcement RBAC en handlers Socket.IO y rutas HTTP. Revisar también CORS, manejo de errores y secretos. No copiar la base SQLite, archivos de resultados con datos, ni credenciales.
- Validación de esta iteración: inventario ZIP e inspección estática de entrypoint, base de datos, manifiesto y cliente WebSocket. No se ejecutaron npm install, tests, Playwright, build ni servidor; no se declara PASS funcional.
- Próxima tarea atómica: diseñar el mapa de integración de handlers/eventos y endpoints entre `server.js` original y módulos de seguridad actuales; localizar todos los puntos de entrada y definir tests de regresión antes de tocar código.


## Mapa de integración del backend histórico — 21/12/2026

- Se completó el inventario estático de `server.js` y `database.js` del ZIP recuperado, y se contrastó con `mobile_auth.js`, `authz.js` y `api_route_auth.js` actuales de la rama.
- **Namespaces y eventos Socket.IO:** `/mobile` recibe `emergency_activated`, `emergency_resolved`, `location_update` y `emergency_cancelled`; `/dashboard` recibe `request_initial_data`, `emergency_resolve`, `emergency_cancel`, `emergency_attend`, `emergency_assign`, `simulate_emergency` y `emergency_comment`. El servidor heredado registra listeners sin middleware de identidad/autorización.
- **Mapa RBAC existente:** `authz.js` ya mapea los siete mensajes de Dashboard a permisos. Sin embargo, el servidor del ZIP no importa ni invoca `roleHasPermission` ni `DASHBOARD_MESSAGE_PERMISSIONS`. Los cuatro mensajes entrantes desde móvil tampoco tienen un mapa de permisos/propiedad por UID en el módulo actual.
- **Rutas HTTP heredadas:** `GET /api/emergencies`, `GET /api/emergencies/:id`, `GET /api/stats`, `GET /api/analytics/trends`, `GET /api/analytics/response-times`, `GET /api/notifications`, `GET /api/analytics/locations`, `GET /api/analytics/trigger-types`, `GET /api/analytics/stats`, `GET /api/analytics/dashboard`. No se observa autenticación local en sus definiciones; la política `api_route_auth.js` actual requiere middleware HMAC general salvo prefijos de auth propia, pero no está conectada al servidor heredado.
- **Esquema SQLite:** tablas `emergencies`, `location_history`, `notifications`. No aparece tabla de usuarios, roles ni asignaciones institucionales. Por tanto, no existe en este esquema fuente para resolver roles confiables; no inventar una tabla/semántica sin definir migración y autoridad institucional.
- **Punto de integración mínimo:** añadir middleware de handshake a ambos namespaces; verificar Firebase ID token en `/mobile` y definir identidad de operador/rol confiable para `/dashboard`; mapear eventos Dashboard al RBAC actual; definir autorización de propiedad/acciones para eventos móviles; proteger las diez rutas REST con permisos concretos; restringir CORS por configuración explícita.
- **Hallazgo de regresión adicional:** el caso `simulate_emergency` invoca `handleEmergencyActivated(data, ws)`, pero el identificador `ws` no está definido en ese ámbito; la rama no debe trasladar ese handler sin corregirlo y cubrirlo con prueba.
- No se modificó código funcional en esta tarea de mapeo. No se ejecutaron tests, build ni servidor.
- **Siguiente tarea atómica propuesta:** diseñar y probar el middleware reusable de autenticación Socket.IO para Firebase en `/mobile`, usando `createFirebaseTokenVerifier`, sin aún habilitar rutas ni modificar handlers de negocio.


## Iteración implementada: middleware Firebase para Socket.IO /mobile — 21/12/2026

- Añadido `dashboard/emergency-dashboard-master/mobile_socket_auth.js`, que exporta middleware Socket.IO y un helper para registrarlo exclusivamente en el namespace `/mobile`.
- Reutiliza `createFirebaseTokenVerifier` desde `mobile_auth.js`; conserva la comprobación de revocación de Firebase (`verifyIdToken(token, true)`).
- El middleware lee `handshake.auth.firebaseIdToken`, rechaza tokens ausentes/malformados o fallidos y fija `socket.data.uid` únicamente con el UID devuelto por Firebase. Ignora cualquier UID enviado por el cliente y no filtra detalles internos de autenticación.
- Añadido `tests/mobile_auth.test.js`; cubre autenticación válida, comprobación de revocación, ausencia de token, rechazo del verificador, resistencia a UID suplantado y registro en `/mobile`.
- Validación local ejecutada: `node --check mobile_socket_auth.js` PASS; `node tests/mobile_auth.test.js` PASS. No se ejecutó un servidor Socket.IO real ni una prueba con Firebase/credenciales reales.
- **Límite de integración:** la rama no contiene `dashboard/emergency-dashboard-master/server.js`; por tanto, el helper queda implementado y probado, pero todavía no está conectado al arranque real del servidor. No se inventó ni creó un entrypoint sustituto.
- Commits publicados: `b67d3e0d66ea9d21382cfcba378bc8201a372844`, `3d11ea73783bf02db007c1b939a8768935a02294`, `aebddafb212c6b5eaec6f35aa04f96c4c9d2a42c`.
- **Próxima tarea:** recuperar/adaptar el entrypoint ejecutable y registrar `registerMobileSocketAuthentication(io)` antes de aceptar conexiones; después probar handshake real con token válido, ausente y revocado.


## Inspección para recuperar server.js ejecutable — 21/12/2026

- Recuperada nuevamente la fuente `emergency-dashboard-master.zip` desde Library (7.956.460 bytes) y extraídos para inspección `server.js` (38.704 bytes) y `database.js` (22.991 bytes).
- El servidor original crea Express, Socket.IO y SQLite, registra `/dashboard` y `/mobile`, expone 10 endpoints HTTP y abre el listener en `0.0.0.0`.
- **No integrado:** el servidor original configura CORS `*`, no autentica el namespace `/dashboard`, no protege los endpoints HTTP y no registra el middleware Firebase nuevo. Copiarlo y añadir solo auth a `/mobile` dejaría rutas y namespace administrativo expuestos.
- Se detectó además una referencia `ws` no definida en el caso `simulate_emergency`.
- Entorno de validación: Node v22.16.0 disponible; módulos `socket.io`, `socket.io-client`, `express`, `cors` y `sqlite3` no están instalados/resolubles. No se pudo ejecutar un handshake real.
- **Resultado:** no se publicó un `server.js` inseguro ni se simuló un PASS. Se mantiene el middleware aislado ya probado y se documenta el bloqueo para adaptar el servidor con cobertura de todas las superficies expuestas.
- **Próxima tarea:** fijar el contrato de autenticación del namespace `/dashboard` y de los 10 endpoints HTTP (roles/fuente confiable y política CORS); luego adaptar el servidor y ejecutar handshake real con dependencias instaladas en entorno reproducible.


## Contrato inicial de roles Firebase Custom Claims — 22/12/2026

- El usuario autorizó usar Firebase Custom Claims como autoridad institucional de roles para Dashboard.
- Añadido `firebase_role.js`: únicamente acepta el claim firmado `role` con uno de estos valores exactos: `admin`, `supervisor`, `operator`, `viewer`. Valores ausentes/desconocidos producen `null`; no hay fallback a datos del cliente.
- `mobile_auth.js` ahora expone el rol allowlisted únicamente después de `verifyIdToken(token, true)`; se conserva la comprobación de revocación. El UID sigue derivándose del token verificado.
- Se amplió `tests/mobile_auth.test.js` para validar el rol autorizado y rechazar claims desconocidos. También se corrigió un import faltante de `createFirebaseTokenVerifier` en esa prueba.
- Validación ejecutada en Node: `node --check` de los dos módulos y prueba aislada del contrato de claim/verifyIdToken con auth inyectada: PASS. No se ejecutó la suite completa del Dashboard ni un servidor integrado.
- **Alcance:** esto establece la fuente de rol; todavía no aplica autenticación a `/dashboard`, HTTP ni CORS. No se afirma que esos recursos estén protegidos.
- **Siguiente tarea atómica:** implementar y probar middleware reutilizable de autenticación HTTP/Socket.IO para Dashboard que exija token Firebase verificado y rol allowlisted; denegar rol ausente/desconocido.


## Middleware de autenticación y RBAC para Dashboard — 22/12/2026

- Añadido `dashboard/emergency-dashboard-master/dashboard_auth.js` con middleware reutilizable HTTP y Socket.IO para el namespace `/dashboard`.
- HTTP acepta exclusivamente `Authorization: Bearer <Firebase ID token>`; Socket.IO lee `handshake.auth.firebaseIdToken`. Ambos reutilizan `createFirebaseTokenVerifier`, que ejecuta Firebase Admin `verifyIdToken(token, true)`.
- Se exige UID verificado y claim `role` allowlisted (`admin`, `supervisor`, `operator`, `viewer`). Claim ausente/desconocido se deniega con 403; token ausente/inválido con 401.
- Se admite `requiredPermission` opcional y se aplica mediante `roleHasPermission` de `authz.js`. La identidad/rol se fijan en el servidor (`req.auth` y `socket.data)); se ignoran UID/rol enviados por cliente.
- Añadido `tests/dashboard_auth.test.js`: token ausente/inválido, role ausente/desconocido, permiso permitido/denegado, UID/rol spoofing y registro del middleware en `/dashboard`.
- Validación ejecutada en entorno Node aislado con verifier falso y política RBAC equivalente: `node --check` para módulo y test PASS; `Dashboard HTTP/Socket.IO auth tests: PASS`. La suite se ejecutó contra una copia local de los archivos nuevos y un stub de `mobile_auth.js`; no constituye prueba integrada contra Firebase ni contra el servidor Socket.IO/Express real.
- Commits publicados: `1ad94d2596c4fdf2156a54b1459eb5f79a6507c4` y `ab2d6fc4bf6dd72db568284d08af7d560fab42fe`.
- **No integrado en runtime:** la rama todavía carece de `server.js`; no se ha aplicado middleware a endpoints reales ni registrado los namespaces durante el arranque. No declarar Dashboard protegido todavía.
- **Siguiente tarea atómica:** recuperar y adaptar el entrypoint del ZIP maestro, mapeando explícitamente las diez rutas HTTP y eventos Socket.IO para aplicar permisos; antes de publicar, definir allowlist CORS configurable y validar que ninguna ruta quede expuesta.


## Preparación de integración del entrypoint — corrección de Bearer parser — 22/12/2026

- Recuperada e inspeccionada la fuente original `server.js` desde `emergency-dashboard-master.zip`; la rama sigue sin contener `server.js` ni `database.js`.
- Confirmado en la fuente heredada: 10 rutas GET bajo `/api`, 7 eventos de Dashboard (`request_initial_data`, `emergency_resolve`, `emergency_cancel`, `emergency_attend`, `emergency_assign`, `simulate_emergency`, `emergency_comment`) y 4 mensajes móviles. El código original mantiene CORS `*` y no protege los handlers.
- Detectado defecto en el middleware nuevo: el patrón Bearer escapaba incorrectamente el espacio en blanco y rechazaba tokens válidos que contuvieran la letra `s`. Corregido a `/^Bearer (\\S+)$/i`.
- Ampliado `tests/dashboard_auth.test.js` con token válido que contiene `s`, token demasiado corto y valor Bearer con contenido extra.
- Validación ejecutada: comprobación Node aislada del parser Bearer PASS. No se ejecutó aún la suite completa de tests ni servidor real.
- Commits publicados: `64f28c171ff00a3f2b324f1a07a0b2d4d8802917` y `ab8307992a1420404047dcf26261bc0db0bc4cfa`.
- **Próxima tarea atómica:** crear política CORS fail-closed configurable por `DASHBOARD_CORS_ORIGINS`, rechazar wildcard/valores inválidos y cubrirla con tests. Luego adaptar el entrypoint usando esa política antes de habilitar rutas y namespaces.


## Iteración implementada: política CORS explícita — 22/12/2026

- Añadido `dashboard/emergency-dashboard-master/cors_policy.js`: carga `DASHBOARD_CORS_ORIGINS` como lista separada por comas, exige al menos un origen y valida orígenes HTTP(S) canónicos sin ruta, credenciales, query ni fragmento.
- Rechaza wildcard (`*` y subdominios wildcard), origen opaco `null`, entradas vacías, duplicados y valores malformados.
- Proporciona validador y callback compatibles con las opciones `origin` de Express CORS y Socket.IO. Orígenes no listados reciben `false`; solicitudes sin cabecera `Origin` se permiten porque no son solicitudes CORS y siguen sujetas a autenticación.
- Añadidos tests unitarios de configuración válida/insegura, allowlist, rechazo de origen externo y callback.
- Validación local ejecutada: `node --check` para módulo y test, y `node tests/cors_policy.test.js`: PASS.
- **Límite de esta iteración:** el helper aún no está conectado al servidor; `server.js` sigue ausente en la rama. No se declara CORS de runtime protegido ni se inventan dominios. El servidor deberá llamar a `createCorsPolicyFromEnv()` al iniciar y usar `originCallback` tanto en Express como en Socket.IO.


## Iteración de evaluación: conexión CORS al servidor — 22/12/2026

- Se volvió a comprobar la rama activa: `dashboard/emergency-dashboard-master/server.js` y `database.js` no existen en ella.
- Se inspeccionó el `server.js` del ZIP maestro (38.704 bytes). No es seguro publicarlo sin adaptación: configura CORS wildcard, mantiene las diez rutas HTTP sin autenticación y registra los namespaces `/dashboard` y `/mobile` sin middleware Firebase.
- La integración Socket.IO requiere dos controles distintos: `cors.origin` para el transporte HTTP long-polling y `allowRequest` para rechazar handshakes WebSocket de orígenes no permitidos. Conectar solo el callback CORS no protege el transporte WebSocket.
- No se copió ni publicó el servidor heredado y no se declaró CORS activo en runtime. Se detuvo la tarea antes de habilitar rutas o sockets inseguros.
- Próxima tarea: recuperar selectivamente el entrypoint y conectarlo solo junto con autenticación Firebase, RBAC por cada ruta/evento y política CORS (incluido `allowRequest`); después validar Express, polling y WebSocket con orígenes permitidos/rechazados.


## Iteración correctiva — parser Bearer del Dashboard — 22/12/2026

- **Defecto reproducido:** `dashboard_auth.js` contenía `\\S` en el literal de expresión regular, por lo que el parser esperaba una barra invertida literal y rechazaba tokens Firebase normales (incluidos los que contienen `s`).
- **Corrección publicada:** `TOKEN_PATTERN` ahora usa `\S+`, que reconoce una secuencia no vacía de caracteres sin espacios después de `Bearer`.
- **Regresión cubierta en el test existente:** token válido de 30 caracteres que empieza por `s`, token demasiado corto y texto adicional después del token.
- **Validación ejecutada en esta iteración:** comprobación Node del patrón corregido: PASS. No se ejecutó la suite completa `tests/dashboard_auth.test.js` ni una petición HTTP/handshake real.
- **Commit de código:** `e09e5fe6ab7d77e61be860586bafa6af7833b010`.
- **Alcance:** se corrige este defecto concreto; no conecta aún el middleware al servidor ejecutable ni cierra el bloqueo de integración del backend.


## Iteración de recuperación del entrypoint — 22/12/2026

- Recuperado y leído desde la fuente maestra de Library el `server.js` original (38.704 bytes) y `database.js` (22.991 bytes); no se volvió a solicitar el ZIP.
- Confirmado el mapa de runtime: 10 rutas HTTP GET, 7 tipos de mensajes administrativos en `/dashboard` y 4 tipos de mensajes móviles en `/mobile`.
- **Nuevo hallazgo bloqueante:** el esquema SQLite heredado no contiene `owner_uid` (ni campo equivalente) en `emergencies`; `createEmergency` no persiste UID y `parseEmergencyFromDB` no lo recupera. Los handlers móviles de resolución, cancelación y actualización de ubicación buscan emergencias solo por ID. Autenticar el socket por Firebase UID no evita que un usuario autenticado intente operar sobre una emergencia ajena.
- No se conectó ni publicó el servidor: hacerlo antes de introducir y probar propiedad por UID permitiría mutaciones cruzadas entre ciudadanos. Tampoco se copió `emergencies.db`.
- **Configuración pendiente de despliegue:** no hay orígenes reales confirmados para `DASHBOARD_CORS_ORIGINS`. El código debe fallar cerrado si falta la variable; no se inventan dominios.
- Próxima tarea atómica: diseñar e implementar migración compatible de `owner_uid`, persistencia y comprobación de titularidad para mensajes móviles, con pruebas de aislamiento entre UIDs. Después se adapta el entrypoint con auth/RBAC/CORS y `allowRequest` WebSocket.
- Validación de esta iteración: inspección estática del ZIP y de los helpers actuales. No se ejecutó servidor, SQLite, Express ni handshake Socket.IO; no se declara integración PASS.


## Iteración: primitivas de titularidad por UID — 22/12/2026

- Añadido `dashboard/emergency-dashboard-master/emergency_ownership.js` con migración idempotente `owner_uid`, consulta `id + owner_uid`, actualización SQL condicionada por ambos campos e inserción que exige incluir `owner_uid` y recibe el UID verificado como último parámetro.
- Añadido `tests/emergency_ownership.test.js`: migración única, lectura por titular, rechazo de UID ausente, update que no afecta filas ajenas y creación con UID obligatorio.
- Validación ejecutada: `node --check` del módulo y test; `node tests/emergency_ownership.test.js`: PASS. Prueba SQLite independiente con Python: migración de esquema legado, fila histórica sin titular, lectura y mutación aisladas por UID: PASS.
- Publicado en la rama de integración. No se restauró ni conectó aún `database.js`/`server.js`; estas primitivas todavía no están llamadas por los handlers móviles. No declarar la protección runtime activa.
- Próxima tarea: integrar estas primitivas en la capa SQLite y en `emergency_activated`, `emergency_resolved`, `emergency_cancelled` y `location_update`, usando exclusivamente `socket.data.uid`; luego probar el flujo de extremo a extremo.


## Continuidad backend — adaptación local de database.js — 22/12/2026

- Se volvió a comprobar la rama activa: `dashboard/emergency-dashboard-master/database.js` y `server.js` siguen ausentes en GitHub.
- Existe una adaptación local de `database.js` recuperado del ZIP maestro (755 líneas), con inicialización/migración secuencial, columna `owner_uid`, creación que exige UID verificado, lectura por titular y actualización condicionada por `id + owner_uid`.
- Validación local informada y conservada: `node --check` del módulo y test; `tests/database_ownership.test.js` PASS con adaptador SQLite simulado. No se ejecutó contra el paquete sqlite3 Node real.
- La adaptación local todavía no está publicada en la rama. No se declara integrada.
- Siguiente paso: trasladar y revisar el archivo completo en la rama de integración; después adaptar los cuatro handlers móviles para usar exclusivamente `socket.data.uid` y las operaciones de titularidad. No habilitar el runtime antes de cubrir todas las rutas y eventos con auth/RBAC/CORS.


## Iteración 22/12/2026 — publicación de database.js detenida por transferencia

- Se recuperó la adaptación local completa de `database.js` (755 líneas) desde el trabajo previo; no se sustituyó por una versión abreviada.
- Validación repetida en el entorno local: `node --check database.js` PASS; `node --check tests/database_ownership.test.js` PASS; `node tests/database_ownership.test.js` PASS con adaptador SQLite simulado.
- Confirmado que la rama de integración aún no contiene `dashboard/emergency-dashboard-master/database.js` ni el entrypoint `server.js`.
- La integración GitHub disponible permite crear blobs/archivos pasando el contenido como texto, pero no ofrece una operación que lea el archivo del entorno local. El contenido completo no puede transferirse de forma íntegra mediante las herramientas actuales sin copiar manualmente el archivo entero; no se publicó una versión parcial ni se declaró éxito.
- No se conectaron todavía los cuatro mensajes móviles. Se inspeccionó el dispatcher heredado: solo `emergency_activated` pasa el socket; resolución, ubicación y cancelación no lo pasan y usan actualización genérica.
- Próximo paso: habilitar un canal de transferencia íntegra del archivo o una sesión de edición GitHub que acepte el archivo local; luego publicar y verificar el archivo antes de modificar handlers. No tocar `main`, no fusionar ni desplegar.


## Actualización — estado de integración de propiedad móvil — 22/12/2026

- La adaptación local `database.js` está disponible (755 líneas; SHA-256 `72ac9dcbd0a0f9ab1bce5d8cab14535c0b4e60b4bc2ebc5bbae29d7cac522f71`) y pasó validaciones de sintaxis y tests de contrato simulados en la iteración previa.
- La ruta `dashboard/emergency-dashboard-master/database.js` sigue ausente en la rama remota. No se pudo transferir el archivo porque las herramientas GitHub conectadas no admiten leer rutas del entorno local ni subir archivos locales directamente.
- Se detiene la integración de los cuatro mensajes móviles hasta publicar y verificar íntegramente la capa de datos; no se reemplaza el archivo por una reconstrucción parcial.


## Iteración completada: publicación de database.js con titularidad UID — 22/12/2026

- Publicado íntegramente `dashboard/emergency-dashboard-master/database.js` en la rama de integración.
- Verificación remota: 755 líneas, 25.262 caracteres; el contenido remoto coincide byte por byte con el archivo adjunto. Blob SHA: `8ef4c3bc651ae67b1325467bcaddad33173e5fb0`.
- Validación ejecutada sobre la adaptación: `node --check database.js` PASS y `node tests/database_ownership.test.js` PASS (adaptador SQLite simulado; no equivale a integración con SQLite real).
- La capa de datos exige UID verificado para crear emergencias y expone lectura/actualización condicionadas por `owner_uid`.
- **Pendiente:** conectar los cuatro eventos móviles al UID autenticado. La rama todavía no contiene `server.js`; la única fuente disponible es el entrypoint legacy del ZIP, que debe adaptarse antes de publicarse porque usa CORS abierto y no registra autenticación Firebase en los namespaces.


## Iteración completada: servidor y handlers móviles con UID autenticado — 22/12/2026

- Recuperada la fuente ejecutable del ZIP maestro y publicada como `dashboard/emergency-dashboard-master/server.js` en la rama de integración.
- Integrado el middleware Firebase del namespace `/mobile` antes de aceptar conexiones; el UID se obtiene exclusivamente de `socket.data.uid`.
- Los cuatro eventos móviles se despachan pasando el socket autenticado: `emergency_activated`, `emergency_resolved`, `location_update` y `emergency_cancelled`.
- Activación persiste `ownerUid` desde `socket.data.uid`. Resolución, ubicación y cancelación leen por `getOwnedEmergency(id, verifiedUid)` y mutan por `updateOwnedEmergency(emergency, verifiedUid)`, cuyo UPDATE vuelve a incluir `owner_uid` en el WHERE.
- El cache en memoria no se usa para autorizar operaciones móviles. La ruta administrativa del Dashboard conserva su flujo separado.
- CORS abierto fue eliminado del servidor: Express y Socket.IO usan `DASHBOARD_CORS_ORIGINS`; también se conectó autenticación Firebase al namespace `/dashboard` y a `/api`.
- Añadido `tests/mobile_handlers_ownership.test.js`. Validación local: `node --check server.js`, `node --check tests/mobile_handlers_ownership.test.js` y `node tests/mobile_handlers_ownership.test.js`: PASS.
- Publicación: server commit `a2c26bec7085c2d27134f70fef1870748d2e5abb`; test commit `983ca9518a4d2d1904c66595e4d45c310c44adcd`. Los archivos fueron consultados nuevamente en GitHub.
- **No equivale a despliegue ni a prueba integrada:** faltan configuración real de orígenes CORS, prueba SQLite Node real, smoke test con Firebase y revisión de permisos por evento del Dashboard.


## Iteración 22/12/2026 — diagnóstico aislado de runner Ubuntu

- Se creó la rama `integration/runner-health-smoke-2026-12-22` desde la integración backend-monitoring E2E, sin modificar `main` ni fusionar PRs.
- Se modificó únicamente el nombre del workflow mínimo `.github/workflows/runner-health.yml` para disparar un smoke test por `push`; el job solicita `ubuntu-latest` y registra SO, arquitectura y versiones de Node/npm/Python.
- Commit: `f4cf05a47520308e88ed9fdaebb0e9efd6e83106`.
- GitHub registró el run `51145513164` como `queued` al momento de la consulta. Esto confirma que el workflow fue aceptado, pero todavía no confirma asignación de runner ni ejecución de pasos.
- Próximo criterio: si inicia y reporta `SOSPY_RUNNER_SMOKE_TEST=PASS`, investigar por separado el workflow Flutter; si no sale de cola o falla antes del primer paso, conservar el bloqueo de Actions/cuota/política sin tocar código de aplicación.

- **Resultado final del smoke test:** run `51145513164` terminó `failure`; job `157952048532` sin `steps` ni `logs_url`. La descarga de logs devolvió `404 BlobNotFound`. El runner mínimo tampoco llegó a ofrecer evidencia de ejecución. No se modifica código Flutter/dashboard porque la prueba aislada falla antes de demostrar que el entorno ejecute comandos.


## Diagnóstico de facturación Actions — 22/12/2026

- El repositorio `Ferreira1823/S.O.S.-PY-FINAL` es privado y su propietario es `Ferreira1823`; `jorgefepa1996` es la cuenta colaboradora usada para las operaciones de código.
- GitHub documenta que el uso de Actions en repositorios privados se factura al propietario del repositorio, no a quien dispara el workflow.
- La página pública de estado de GitHub informa Actions operativo el 22/12/2026; no hay incidente general reportado para esa fecha.
- El smoke test `51145513164` confirma fallo previo a la ejecución: job `157952048532`, `runner_id=0`, `runner_name` vacío, `steps=[]`, sin logs (`404 BlobNotFound`).
- Hipótesis prioritaria a verificar en facturación del propietario: presupuesto/límite de gasto de Actions, uso incluido agotado o restricción de pago/cuenta. No está confirmada porque la conexión GitHub disponible no expone datos de facturación.
- No se modificará el código Flutter/Android para intentar corregir este fallo de asignación.


## Decisión operativa — cuenta colaboradora y presupuesto de Actions — 22/12/2026

- Las operaciones de GitHub de esta iteración se realizan con la conexión `jorgefepa1996`, que tiene permiso `push` sobre `Ferreira1823/S.O.S.-PY-FINAL`.
- Verificación actual del repositorio: propietario `Ferreira1823`, visibilidad privada, `jorgefepa1996` no es propietario ni administrador (`admin=false`, `push=true`).
- Cambiar la cuenta que inicia un workflow no cambia el propietario al que GitHub imputa el uso de Actions en un repositorio privado. Por tanto, el saldo/presupuesto de Actions de `jorgefepa1996` no se puede asumir disponible para este repositorio mientras siga perteneciendo a `Ferreira1823`.
- No se reintenta el smoke test: el run `51145513164` ya demostró `runner_id=0`, `steps=[]` y ausencia de logs. Repetirlo sin cambiar la condición de facturación/propiedad sería un reintento ciego.
- La siguiente vía técnica para usar el presupuesto de la cuenta nueva es ejecutar el proyecto desde un repositorio cuyo propietario sea `jorgefepa1996` (mediante transferencia autorizada del repositorio o una copia/migración controlada). La conexión actual no tiene permisos de administración/transferencia; no se hará una transferencia, cambio de visibilidad ni copia destructiva sin autorización del propietario.
- Hasta resolver esa condición, la compilación Android real sigue BLOQUEADA; no se declara Flutter/Dart validado.
