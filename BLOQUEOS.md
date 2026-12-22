# BLOQUEOS — S.O.S.PY

## B-2026-12-21-01 — Fuente de pantalla de perfil ciudadano

- **Estado:** RESUELTO COMO DISPONIBILIDAD DE FUENTE; implementación recuperada y publicada en la rama de integración.
- **Fuente verificada:** `panic_button_flutter-master.zip`, 1.508.489 bytes; SHA-256 `321bef363328dd346e78c6b03fd933692ea2f98108f7311918a92c9b45c96f76`.
- **Integridad:** `unzip -t` PASS; 282 entradas.
- **Archivo original:** `panic_button_flutter-master/lib/screens/profile_screen.dart`; 16.893 bytes.
- **Implementación y prueba:** `mobile/panic_button_flutter-master/lib/screens/profile_screen.dart` y `test/screens/profile_screen_test.dart`, publicadas en la rama.
- **Salvaguardas:** consentimiento médico desactivado por defecto; conserva datos existentes del perfil; no envía rutas locales de imagen a Firestore; no almacena CI ni contraseña para biometría.
- **Validación pendiente:** Flutter/Dart SDK no disponible; tests añadidos, todavía no ejecutados.

## B-2026-12-21-02 — Validación Flutter/Dart no ejecutable

- **Estado:** ABIERTO.
- **Comprobación:** `flutter` y `dart` no están disponibles localmente.
- **Acción requerida:** ejecutar `flutter test`, `flutter analyze` y builds Android/iOS en runner Flutter.
- **Regla:** no declarar PASS ni compilación exitosa sin resultados reales.

## B-2026-12-21-03 — Dependencias de PanicHomeScreen ausentes en la rama de integración

- **Estado:** ABIERTO — bloquea la integración de `panic_home_screen.dart`.
- **Fuente:** `panic_button_flutter-master.zip`, SHA-256 verificado `321bef363328dd346e78c6b03fd933692ea2f98108f7311918a92c9b45c96f76`.
- **Comprobación actual:** `StatusCard` fue restaurado de forma autónoma y ya no depende de la pantalla de permisos ausente. Siguen faltando:
  - `lib/screens/emergency_active_screen.dart`
  - `lib/widgets/command_center_drawer.dart`
  - `lib/widgets/security_pin_modal.dart`
  - otras pantallas transitivas todavía no conciliadas.
- **Riesgo:** publicar únicamente PanicHomeScreen dejaría imports no resueltos; copiar versiones antiguas sin conciliar servicios podría revertir correcciones de seguridad/outbox.
- **Decisión:** restaurar dependencias de una en una, verificando contratos actuales. No copiar carpetas completas.

## B-2026-12-21-04 — Implementación de PIN de seis dígitos no recuperada

- **Estado:** CERRADO COMO BLOQUEO DE RECUPERACIÓN; sustituido por reconstrucción autorizada.
- **Declaración histórica:** `docs/FASE5B_AVANCE_COMPONENTE_APP_CIUDADANA.md` informa PIN obligatorio de seis dígitos, migración a `flutter_secure_storage` y actualización de PIN heredados.
- **Auditoría de fuentes:** se inspeccionaron el ZIP Flutter original, `DOC-20261220-WA0021.zip`, los tres ZIP V4 y los ZIP de parche V3/21-12 disponibles en Library. Los ZIP auditados pasan `ZipFile.testzip()` sin errores.
- **Resultado del código:** las fuentes disponibles no contienen la migración segura ni el PIN de seis dígitos. `StorageService` guarda el PIN en SharedPreferences y devuelve `1234`; las pantallas antiguas validan cuatro dígitos.
- **Decisión:** el usuario autorizó explícitamente una reconstrucción nueva. No se presentará como código histórico recuperado.

## B-2026-12-21-05 — servidor principal del dashboard ausente y fuente ZIP insegura

- **Estado:** PARCIALMENTE RESUELTO — la capa de datos está publicada; sigue bloqueada la integración del entrypoint y los cuatro handlers móviles.
- **GitHub (22/12/2026):** `dashboard/emergency-dashboard-master/database.js` ya existe en la rama activa. Verificación remota byte por byte: 755 líneas, 25.262 caracteres, blob SHA `8ef4c3bc651ae67b1325467bcaddad33173e5fb0`. `node --check` y `node tests/database_ownership.test.js` PASS con SQLite simulado.
- **Pendiente en GitHub:** `dashboard/emergency-dashboard-master/server.js` continúa ausente.
- **Fuente legacy:** el ZIP contiene `server.js`, pero usa CORS `*`, no registra middleware Firebase para `/mobile` ni autentica visiblemente los namespaces. Además, los handlers móviles de resolución, ubicación y cancelación no reciben el socket; resolución/cancelación actualizan sin condición de titularidad y ubicación persiste historial antes de validar propietario.
- **Contrato necesario:** registrar autenticación Firebase en `/mobile`; extraer el UID exclusivamente de `socket.data.uid`; pasar el socket a los cuatro handlers; crear emergencias con `ownerUid`; verificar `getOwnedEmergency(id, socket.data.uid)` antes de cualquier mutación y persistir mediante `updateOwnedEmergency(..., socket.data.uid)`. No aceptar UID del payload.
- **Decisión:** no publicar el entrypoint legacy sin adaptación. La conexión de handlers requiere primero reconstruir/publicar el servidor con autenticación de namespace y pruebas de integración; conservar por separado el flujo administrativo del dashboard.

## Conciliación de PR — 21/12/2026

- PR #1 y PR #2 forman la secuencia base de integración; no son trabajos duplicados.
- PR #3 y PR #4 son aportes documentales separados.
- La corrección de reintentos por titular de PR #5 ya se aplicó a la rama activa (`canPromptEvidenceForUser`, conservación de pendientes y revalidación tras renovar token).
- PR #5 permanece abierta en borrador; no fusionar su rama original sin revisar el diff actualizado.
- Ninguna PR fue fusionada y `main` permanece intacta.

## B-2026-12-21-06 — Validación de seguimiento GPS pendiente de Flutter SDK

- **Estado:** ABIERTO solo para validación de ejecución.
- **Implementación:** `TrackingSettingsScreen` restaurada y publicada en la rama de integración; sus imports y firmas se contrastaron con `LocationService`, `ConnectivityService`, `HomeController` y dependencias declaradas.
- **Limitación:** no se puede ejecutar `flutter analyze`, pruebas widget ni build Android/iOS porque el entorno no tiene Flutter/Dart SDK.
- **Acción requerida:** ejecutar esas validaciones en un runner Flutter antes de considerar el módulo apto para piloto.

## B-2026-12-21-08 — Runner CI sin ejecución de jobs Flutter

- **Estado:** ABIERTO — impide validar automáticamente esta iteración.
- **Evidencia:** GitHub Actions workflow run #324 (`S.O.S.PY verification`) asociado al commit `d5ad0d9cc16649edd08d8a2220139156aa43afae` terminó en `failure` en los cuatro jobs (`backend-and-database`, `police-android-debug-build`, `police-ios-no-codesign-build`, `flutter-static-validation`).
- **Diagnóstico disponible:** GitHub reporta `runner_id = 0`, arrays `steps` vacíos y los logs de los jobs devuelven 404 BlobNotFound. No se puede determinar si falló la asignación del runner o el inicio del job; no existe evidencia de fallo de compilación/test del código.
- **Reintento:** se solicitó `rerun_failed_workflow_run_jobs` sobre el run #324. En el attempt 2, `backend-and-database`, `flutter-static-validation` y `police-android-debug-build` permanecieron/terminaron sin runner asignado (`runner_id=0`, `steps=[]`); el job macOS también falló inmediatamente sin runner. No se pudo ejecutar ninguna prueba.
- **Límite de permisos:** desde el conector disponible se puede reintentar un workflow, pero no administrar la configuración de Actions, facturación, límites de minutos ni registrar runners self-hosted. No es posible reparar esa configuración desde un commit de código.
- **Comprobación del propietario (21/12/2026, captura móvil):** Settings → Actions → General muestra «Permitir todas las acciones y flujos de trabajo reutilizables» seleccionado; Actions está habilitado a nivel de repositorio. Settings → Actions → Runners muestra «No hay corredores configurados», es decir, no hay runners *self-hosted* registrados.
- **Interpretación corregida:** la ausencia de runners self-hosted es normal si el workflow usa runners administrados por GitHub. El workflow declara `ubuntu-latest` y `macos-latest`; por tanto, no se debe registrar un runner propio solo para solucionar este caso. La captura no demuestra que GitHub-hosted runners estén disponibles ni explica el `runner_id=0` observado.
- **Estado del diagnóstico:** no se ha identificado la causa raíz del fallo de asignación/inicio. La pantalla de uso de facturación muestra consumo global aproximado, pero no se abrió el desglose de Actions; el usuario decidió continuar sin contratar servicios ni revisar pagos ahora. No atribuir el bloqueo a cuota o facturación sin evidencia.
- **Siguiente acción técnica:** no repetir reintentos ciegos. Mantener el bloqueo documentado; cuando el servicio de Actions permita iniciar jobs, ejecutar primero el test PIN, `flutter analyze` y luego los builds. El workflow actual valida citizen con analyze/test, pero su job Android construye la app policial, no la ciudadana; el proyecto Android nativo ciudadano no está versionado y requerirá scaffold antes de afirmar un APK.

## B-2026-12-21-07 — Compatibilidad Android de almacenamiento seguro sin verificar

- **Estado:** PARCIALMENTE RESUELTO — decisión de producto tomada y dependencia/servicio implementados; sigue bloqueada la verificación del minSdk efectivo y el build Android.
- **Autorización:** el usuario aprobó reconstruir el PIN de seis dígitos y el almacenamiento seguro como implementación nueva, y aceptó Android API 24 como mínimo de producto.
- **Comprobaciones:** `pubspec.yaml` fija Dart `^3.11.1` y contiene `flutter_launcher_icons.min_sdk_android: 21`. La ruta `mobile/panic_button_flutter-master/android` no existe en la rama (GitHub responde 404 al consultar ese directorio).
- **Riesgo:** no está disponible el proyecto Android nativo ni su `minSdk` efectivo. La versión actual de `flutter_secure_storage` tiene requisitos Android que deben conciliarse con el mínimo de dispositivos que S.O.S.PY soportará; cambiar ese mínimo sin conocer la política del producto podría excluir teléfonos.
- **Evidencia adicional (21/12/2026):** documentación y changelog oficial de `flutter_secure_storage`: línea 10.x requiere Android API 23; línea 11.x elevó `minSdk` a API 24. La configuración `flutter_launcher_icons.min_sdk_android: 21` no demuestra el `minSdk` efectivo de la aplicación. El repositorio no contiene `android/app/build.gradle` ni `build.gradle.kts`. Referencias: https://pub.dev/packages/flutter_secure_storage/changelog y https://pub.dev/packages/flutter_secure_storage.
- **Decisión:** el usuario confirmó API 24. Se incorporó flutter_secure_storage ^11.2.0 y se implementó almacenamiento seguro/migración en StorageService con pruebas unitarias. El valor heredado queda en una clave segura separada y no autentica el cierre SOS; la copia en SharedPreferences solo se elimina tras lectura de verificación.
- **Pendiente real:** el proyecto Android nativo (android/app/build.gradle o .kts) no existe en esta rama, por lo que todavía no se puede verificar ni fijar minSdk = 24. Tampoco hay Flutter/Dart SDK local para resolver dependencias y ejecutar pruebas/build. No integrar UI de PIN ni pantalla de emergencia hasta validar el contrato y los tests en runner Flutter.


### Actualización de diagnóstico — workflow #334, attempt 2 (21/12/2026)

- Se comprobó que el workflow usa `ubuntu-latest` para backend, Flutter y Android policial, y `macos-latest` para iOS. No depende de runners self-hosted.
- Se consultó el estado público de GitHub: no figura incidente de Actions para el 21/12/2026. Esto no descarta un problema específico de cuenta/repositorio.
- Se reintentaron los jobs fallidos del run #334. En attempt 2, `police-ios-no-codesign-build` volvió a terminar en failure con `runner_id=0` y cero steps; `backend-and-database`, `flutter-static-validation` y `police-android-debug-build` permanecían queued al último sondeo, sin runner asignado y sin steps. No se ejecutaron las validaciones solicitadas.
- El fallo no puede corregirse editando YAML ni registrando self-hosted runners con la evidencia actual. Se mantiene bloqueado hasta que GitHub asigne runners; no se repite el reintento en bucle. No se atribuye a facturación sin detalle de Actions.


### Seguimiento de runners — workflow #335 (21/12/2026)

- Se consultaron los cuatro jobs del run #335 (commit `cd2d41c2e70be293d28f1bb505459221057367f3`). Todos terminaron `failure`, con `runner_id=0` y `steps=[]`: `backend-and-database`, `flutter-static-validation`, `police-android-debug-build` y `police-ios-no-codesign-build`.
- La página oficial GitHub Status informa Actions operativo y no registra incidente el 21/12/2026. Esto descarta un incidente general publicado, pero no descarta restricciones específicas de cuenta/repositorio ni un fallo de aprovisionamiento no publicado.
- No hay logs de ejecución ni steps porque los jobs no llegaron a iniciar en un runner. No existe evidencia técnica para atribuir la causa a YAML, código Flutter, cuota o permisos de workflow.
- Se detiene el diagnóstico automatizado aquí: no repetir reintentos sin un cambio observable ni registrar runners propios. Para continuar con la causa raíz se necesita información administrativa de Actions/usage o respuesta de soporte GitHub sobre jobs fallidos antes de iniciar. Validaciones de PIN, analyze y backend permanecen sin ejecutar.


### Confirmación adicional — workflows #338–#340 (21/12/2026)

- Se consultaron los jobs de los runs #338, #339 y #340. Los cuatro jobs de cada run terminaron `failure`, `runner_id=0`, `steps=[]`; por tanto, no existe salida de test, analyze, backend ni build que pueda depurarse como error de código.
- GitHub Status muestra Actions como operativo y sin incidentes reportados el 21/12/2026: https://www.githubstatus.com/. Esto no excluye límites, políticas o fallos de aprovisionamiento específicos de la cuenta.
- El conector disponible permite leer/reintentar jobs, pero no administrar cuotas/billing, políticas administrativas ni abrir un caso de soporte en nombre del propietario. No hay base para alterar el workflow o afirmar que el runner quedó reparado.
- **Bloqueo para el propietario:** abrir un caso en GitHub Support (https://support.github.com/contact) con repositorio privado `Ferreira1823/S.O.S.-PY-FINAL`, workflow `S.O.S.PY verification`, runs #338–#340, y solicitar investigación de jobs que fallan al aprovisionar GitHub-hosted runners (`runner_id=0`, `steps=[]`) pese a usar labels estándar `ubuntu-latest`/`macos-latest` y tener Actions habilitado. No compartir tokens ni secretos. Adjuntar captura de Actions General y detalle de Actions usage/limits si soporte lo solicita.


### Nueva evidencia reproducible — runs #342 y #343 (21/12/2026)

- Consulta directa a GitHub REST sobre runs #342 (ID `50904013367`, push) y #343 (ID `50904016686`, pull_request), ambos en el commit `f483c7b5671cdda0139b4edf6a224c062987ab9d`.
- Los ocho jobs terminaron `failure` sin asignación de runner: `runner_id=0`, `runner_name=""`, `steps=[]`. Se solicitaron únicamente labels estándar `ubuntu-latest` y `macos-latest`.
- Los logs consultados para los cuatro jobs del run #343 respondieron 404 `BlobNotFound`; no hay logs de pasos que permitan diagnosticar una excepción de Flutter, Node, Gradle o Xcode.
- La falla se produce antes de ejecutar comandos. Por lo tanto, no hay evidencia de que modificar el código, las dependencias o el YAML vaya a corregir el problema; tampoco hay endpoint/permisos disponibles en la conexión actual para cambiar límites de Actions o reparar el aprovisionamiento del lado de GitHub.
- **Estado:** B-2026-12-21-08 continúa ABIERTO. No repetir runs por commits documentales ni hacer reruns sin cambio observable. No contratar ni registrar runners propios como supuesto arreglo.
- **Validaciones aún pendientes:** cinco pruebas PIN, `flutter analyze`, backend/database y builds. Todas siguen SIN EJECUTAR.


### Seguimiento confirmado — workflow #354 (22/12/2026 UTC)

- Run ID: `50905961582`, commit `e94e6fb89807d5e204cb94536daa73c32ba88307`, intento 3.
- Consulta actual de jobs: los cuatro (`backend-and-database`, `flutter-static-validation`, `police-android-debug-build`, `police-ios-no-codesign-build`) terminaron `failure`.
- La respuesta disponible devuelve `steps=null` y `logs_url=null` para los cuatro jobs. La descarga de logs ya había respondido 404 BlobNotFound. Esta interfaz no expone en esta respuesta los campos completos de runner; por ello no se vuelve a afirmar un `runner_id=0` para este run sin evidencia visible.
- Resultado: no hay evidencia de que haya arrancado Flutter, Node, SQLite, Gradle o Xcode. Tampoco hay evidencia suficiente para identificar la causa raíz ni para corregirla desde el YAML.
- El workflow mantiene un defecto independiente de disparadores: filtra la rama `integración/**` (con tilde), mientras la rama de integración real es `integration/backend-monitoring-e2e-2026-12-21` (sin tilde). Esto puede impedir disparos por push a la rama real; **no explica** el fallo de jobs del run #354, que se originó por `pull_request`. Se deja para una tarea atómica separada.
- No se inicia otro rerun ni se modifica el workflow en esta iteración. El siguiente paso para resolver el aprovisionamiento requiere investigación de GitHub Support sobre el run #354 y los runs previos #342–#343, con labels `ubuntu-latest`/`macos-latest`, jobs fallidos antes de pasos y ausencia de logs.
- Las herramientas conectadas permiten inspeccionar y reintentar runs, pero no exponen la administración de Actions/billing ni la apertura de casos de soporte. No se puede afirmar que el runner esté reparado desde esta sesión.
- Las pruebas PIN, `flutter analyze`, backend/database y builds siguen sin ejecutar. Mantener cerrada la puerta de calidad hasta obtener un job que arranque y produzca logs.


### Actualización — workflow de integración corregido (21/12/2026)

- **Defectos del workflow corregidos en la rama activa:** filtros de rama cambiados de `integración/**` a `integration/**`; opción de empaquetado iOS cambiada de `--keyParent` a `--keepParent`.
- **Verificación:** el archivo real tenía indentación correcta en todos los jobs; no se modificó. Se comprobaron las sustituciones y la estructura de los jobs mediante validación textual.
- **Estado de este defecto:** RESUELTO en el YAML publicado. Referencia de commit: 0890fce77eb064be259248375de0413ea074b13c.
- **No confundir con B-2026-12-21-08:** el bloqueo de aprovisionamiento de GitHub-hosted runners sigue ABIERTO. No se ejecutó ningún job como parte de esta corrección, por lo que no hay evidencia de que Actions haya quedado operativo ni de que tests/builds pasen.


### Seguimiento posterior a la corrección — workflow #355 (21/12/2026)

- La corrección del workflow se disparó automáticamente por `push` al commit `0890fce77eb064be259248375de0413ea074b13c`; esto confirma que el filtro de rama ya permite iniciar el workflow.
- Run #355, ID `50936349640`: los cuatro jobs (`police-ios-no-codesign-build`, `backend-and-database`, `police-android-debug-build`, `flutter-static-validation`) terminaron `failure`.
- La respuesta disponible no incluye `logs_url` ni `steps` para ninguno de los cuatro jobs. No hay evidencia de que los comandos hayan empezado ni de un error de compilación/test. La respuesta tampoco incluye los campos de runner; no se atribuye una causa concreta.
- Resultado: queda confirmada la corrección del disparador de rama, pero **no** la recuperación de GitHub-hosted runners. B-2026-12-21-08 permanece ABIERTO. No hacer rerun ciego.


## B-2026-12-21-09 — Contrato de autenticación móvil ↔ Dashboard sin conciliar

- **Estado:** ABIERTO — bloquea la restauración segura de la pantalla de configuración del Dashboard.
- **Fuente móvil heredada:** `dashboard_config_screen.dart` guarda URL, token y URL fallback; el token se almacena mediante SharedPreferences en texto plano.
- **Rama actual:** no contiene `dashboard_config_screen.dart`. Su `StorageService` conserva getters/setters heredados de `dashboard_token`, pero el `ConnectivityService` actual no los utiliza.
- **Contrato móvil actual:** conexión Socket.IO a `/mobile` con `firebaseIdToken` emitido por FirebaseAuth en el handshake. El token API configurable no forma parte de ese flujo.
- **Backend heredado:** el `server.js` del ZIP del Dashboard no contiene referencias a Firebase, JWT, handshake auth ni token. No se considera una implementación compatible ni segura para restaurar directamente.
- **Riesgo:** reintroducir la pantalla como está daría la impresión de que el token API controla la conexión cuando no es consumido por el cliente actual, y mantendría un secreto en almacenamiento no cifrado.
- **Decisión:** no copiar la pantalla ni usar el token heredado. Mantener la puerta cerrada hasta conciliar middleware backend de Firebase/roles y contrato de Socket.IO/HTTP. Después, decidir si el token API se elimina, se migra a almacenamiento seguro o se reemplaza por credenciales Firebase según el contrato validado.
- **Validación:** inspección estática de rama y ZIP; no se ejecutaron tests ni builds.


## B-2026-12-21-10 — Backend ejecutable ausente para conectar Firebase y RBAC

- **Estado:** ABIERTO — bloqueante para integrar de forma segura la app ciudadana con Dashboard.
- **Hecho comprobado:** existen módulos aislados `mobile_auth.js`, `authz.js`, `api_route_auth.js`, `mobile_message_queue.js` y `evidence_preview_token.js`; la matriz RBAC tiene prueba unitaria aislada.
- **Ausencia comprobada en la rama:** `server.js`, `database.js`, handlers Socket.IO, rutas HTTP y frontend. El script de aceptación confirma que sin `server.js`/ `database.js` debe emitir NO-GO.
- **Riesgo:** no está probado que el token Firebase se verifique durante el handshake `/mobile`, que el UID se fije desde el token, que los roles se resuelvan desde fuente confiable ni que cada mensaje/ruta aplique RBAC. Los bypass de `api_route_auth.js` son peligrosos si los handlers propios no están realmente conectados.
- **Contrato requerido:** Flutter envía Firebase ID token en Socket.IO `auth.firebaseIdToken`; backend verifica con Firebase Admin y revocación, deriva UID de claims verificados, carga rol institucional desde base de datos confiable y autoriza cada acción por permiso. Ignorar UID/rol enviados por cliente. Las rutas móviles/preview excluidas del HMAC deben tener autenticación propia probada.
- **Decisión:** no reintroducir `dashboardToken` como secreto estático en el móvil; no crear un servidor nuevo a partir de suposiciones; no habilitar bypass de autenticación sin handler protegido.
- **Dato necesario:** fuente maestra del backend ejecutable compatible con la base de datos y sus rutas/handlers, para revisión e incorporación selectiva. No incluir `.env`, credenciales de servicio, tokens, bases con datos reales ni evidencias privadas.
- **Validación pendiente:** tests de verificación token válido/ausente/revocado, handshake Socket.IO, UID ajeno, resolución de rol, permisos por mensaje y rutas HTTP; pruebas integradas con Firebase de staging.


## B-2026-12-21-11 — Fuente maestra Dashboard recuperada, pero backend heredado sin autenticación

- **Estado:** ABIERTO — bloquea la integración directa del backend histórico.
- **Fuente recuperada:** `emergency-dashboard-master.zip` ya estaba en Library y fue inspeccionado. Incluye `server.js`, `database.js`, frontend React, manifiesto/lockfile y pruebas; por estructura es la fuente ejecutable completa candidata del Dashboard.
- **Defectos comprobados en el entrypoint heredado:** los namespaces Socket.IO `/mobile` y `/dashboard` aceptan conexiones sin autenticación; no se encontró Firebase/JWT/validación de token en handshake; CORS global permite `*`; rutas REST inspeccionadas no muestran middleware de autenticación.
- **Incompatibilidad:** Flutter actual envía `auth.firebaseIdToken` al namespace `/mobile`; el servidor heredado no verifica ese campo ni conecta con `mobile_auth.js`/RBAC actuales. Copiarlo sin cambios reabriría acceso no autenticado.
- **Riesgo de datos:** el ZIP incluye `emergencies.db`. No se inspeccionaron sus registros ni se copiará al repositorio; podría contener datos personales/operativos. El README además expone credenciales de demostración `admin/admin123`, que no deben reutilizarse.
- **Decisión:** no importar el ZIP entero ni reemplazar las políticas de seguridad actuales. Integrar selectivamente el servidor y esquema tras mapear handlers, rutas y eventos; añadir pruebas de token ausente/válido/revocado, UID no confiable, roles/permisos y acceso HTTP. Restringir CORS y retirar credenciales de demostración.
- **Validación:** inspección estática de ZIP. No se ejecutaron tests, build ni servidor.
- **Dato necesario para cerrar:** completar el mapa de todos los handlers Socket.IO y rutas HTTP, identificar la fuente confiable de roles en el esquema de base de datos y definir migración sin importar la base de datos incluida.


### Ampliación de B-2026-12-21-11 — mapa de handlers, rutas y persistencia

- **Socket.IO heredado:** `/mobile` recibe `emergency_activated`, `emergency_resolved`, `location_update`, `emergency_cancelled`; `/dashboard` recibe `request_initial_data`, `emergency_resolve`, `emergency_cancel`, `emergency_attend`, `emergency_assign`, `simulate_emergency`, `emergency_comment`. Ningún listener aplica autenticación o RBAC.
- **RBAC sin enforcement:** el mapa actual `DASHBOARD_MESSAGE_PERMISSIONS` cubre los siete eventos de Dashboard, pero el servidor heredado no importa ni ejecuta la política. Los mensajes móviles carecen de política de identidad/propiedad asociada a UID.
- **HTTP sin enforcement:** diez rutas GET de emergencias, estadísticas, notificaciones y analítica no muestran middleware propio. `api_route_auth.js` actual tampoco está conectado a este servidor. Debe definirse permiso por ruta y autenticación efectiva antes de exponerlas.
- **Roles sin fuente de verdad:** las tablas heredadas son `emergencies`, `location_history`, `notifications`; no hay tabla de usuarios/roles/asignaciones. Falta definir la fuente institucional autoritativa y el mecanismo de resolución de rol. No inferir roles desde payload ni añadir esquema improvisado.
- **Defecto funcional adicional:** `simulate_emergency` pasa una variable `ws` no definida a `handleEmergencyActivated`; requerirá corrección y prueba si ese evento se conserva.
- **Plan seguro:** primero middleware de handshake Firebase en `/mobile` y pruebas unitarias con verifier inyectado; después contrato de identidad/rol para `/dashboard`; posteriormente enforcement por evento y ruta, CORS restringido y pruebas integradas. No copiar `emergencies.db`.
- **Estado:** sigue ABIERTO. No se modificó código funcional ni se ejecutaron pruebas en esta iteración.


## B-2026-12-21-11 — Middleware /mobile todavía no conectado al entrypoint ejecutable

- **Estado:** ABIERTO — el middleware está implementado y probado de forma aislada; la integración de runtime queda bloqueada.
- **Implementación:** `dashboard/emergency-dashboard-master/mobile_socket_auth.js` exporta `createMobileSocketAuthMiddleware` y `registerMobileSocketAuthentication(io)`. Reutiliza `mobile_auth.js`, comprueba revocación Firebase y fija el UID verificado en `socket.data`.
- **Pruebas ejecutadas:** `node --check mobile_socket_auth.js` y `node tests/mobile_auth.test.js`, ambas PASS. La suite incluye token válido, ausencia de token, rechazo del verificador, prevención de UID suplantado, registro exclusivo de namespace y `checkRevoked === true`.
- **Causa del bloqueo:** no existe `dashboard/emergency-dashboard-master/server.js` en la rama de integración (fetch GitHub 404). No hay entrypoint real donde registrar el middleware ni ejecutar un handshake Socket.IO integrado.
- **Decisión:** no crear un servidor improvisado ni afirmar que el namespace ya está protegido en runtime. El helper de registro queda listo para conectarse al entrypoint recuperado/adaptado.
- **Siguiente acción:** recuperar/adaptar el servidor ejecutable y registrar el helper antes de los handlers/conexiones; validar handshake real con tokens Firebase de prueba. No usar credenciales reales en tests ni subir secretos.


## B-2026-12-21-12 — server.js heredado no puede habilitarse con solo auth móvil

- **Estado:** ABIERTO — bloquea restaurar y arrancar el backend integrado.
- **Fuente recuperada:** `emergency-dashboard-master.zip` desde Library, 7.956.460 bytes. Inspeccionados `server.js` (38.704 bytes) y `database.js` (22.991 bytes).
- **Riesgos confirmados en `server.js`:**
  - CORS Socket.IO y Express permiten origen `*`.
  - El namespace `/dashboard` no tiene autenticación.
  - Los 10 endpoints HTTP de emergencias/estadísticas/analíticas no muestran middleware de autenticación.
  - El namespace `/mobile` tampoco registra todavía `registerMobileSocketAuthentication(io)`.
  - El handler `simulate_emergency` usa `ws`, variable no definida.
- **Por qué no se hizo un parche parcial:** proteger solo `/mobile` y publicar el resto del servidor dejaría datos y acciones administrativas expuestos. No es aceptable considerar ejecutable/seguro ese resultado.
- **Validación de handshake:** no ejecutable en el entorno actual. Node v22.16.0 está disponible, pero no se resuelven `socket.io`, `socket.io-client`, `express`, `cors` ni `sqlite3`. No se instaló ni se inventó una versión distinta de dependencias; no hubo handshake real.
- **Siguiente requisito:** decidir e implementar autenticación y RBAC para `/dashboard` y los endpoints HTTP, definir origen(es) CORS permitidos y fuente institucional de roles. Después integrar el middleware Firebase móvil, corregir `ws` y ejecutar tests de handshake con dependencias fijadas.
- **Regla:** no copiar el servidor heredado directamente, no habilitar endpoints abiertos y no declarar handshake PASS sin ejecución real.


## Actualización — B-2026-12-21-12 / autoridad institucional de roles — 22/12/2026

- **Decisión del usuario:** autorizado Firebase Custom Claims como fuente oficial de roles institucionales.
- **Implementado:** `firebase_role.js` acepta exclusivamente `admin`, `supervisor`, `operator` y `viewer` desde el claim `role` de un token Firebase ya verificado. Claim ausente/desconocido devuelve `null`; nunca se usa un rol del payload HTTP/Socket.IO.
- **Integración parcial:** `mobile_auth.js` devuelve el rol allowlisted junto con UID/email/exp después de verificar token con comprobación de revocación. Todavía no se ha conectado un middleware de Dashboard/HTTP ni el entrypoint ejecutable.
- **Validación:** sintaxis de módulos y prueba aislada del resolver/verificador PASS. Suite completa y handshake/HTTP reales SIN EJECUTAR.
- **Bloqueos restantes:** el entrypoint `server.js` sigue ausente en la rama; CORS aún no está restringido en un servidor integrado; falta aplicar el contrato a `/dashboard` y a las diez rutas HTTP; falta provisionar Custom Claims para usuarios institucionales mediante proceso administrativo seguro y verificable. No conceder acceso a usuarios sin claim válido.
- **Estado:** fuente de roles definida; integración de runtime sigue ABIERTO. No declarar el backend protegido todavía.


## Actualización — middleware Dashboard HTTP/Socket.IO — 22/12/2026

- **Implementado en rama:** `dashboard/emergency-dashboard-master/dashboard_auth.js` y `tests/dashboard_auth.test.js`.
- **Contrato:** Firebase ID token verificado con revocation check; rol institucional solo desde Custom Claim firmado `role`; roles permitidos `admin`, `supervisor`, `operator`, `viewer`. Token ausente/inválido → 401; rol ausente/desconocido → 403; permiso RBAC insuficiente → 403.
- **Validación aislada:** sintaxis Node y casos de auth/RBAC PASS con verifier falso. No equivale a handshake Socket.IO ni petición Express reales.
- **Pendiente/bloqueante:** `server.js` no existe todavía en la rama. El helper no está conectado al runtime; ninguna de las diez rutas HTTP ni el namespace `/dashboard` debe considerarse protegido por este commit. CORS sigue sin allowlist integrada.
- **Siguiente:** adaptar entrypoint heredado y conectar middleware a todas las rutas/eventos, definir CORS allowlist y probar con dependencias del proyecto instaladas/fijadas. No copiar la base de datos real del ZIP ni publicar el servidor hasta cubrir todas las superficies.


## Actualización — preparación de server.js y corrección Bearer — 22/12/2026

- Fuente original del ZIP inspeccionada: 10 rutas HTTP GET, 7 eventos Dashboard y 4 tipos de mensajes móviles. El entrypoint original no tiene autenticación efectiva y configura CORS wildcard; no se copia directamente.
- Corregido el parser Bearer de `dashboard_auth.js`, que antes rechazaba tokens con letra `s` por escape de regex incorrecto. Se añadieron casos de regresión al test.
- Validación local aislada del parser: PASS. No se ha validado el servidor integrado.
- **Pendiente de configuración:** no hay una lista confirmada de orígenes web de producción/desarrollo en el repositorio. La integración debe usar una allowlist explícita por `DASHBOARD_CORS_ORIGINS` y fallar al arrancar si falta o contiene `*`; no se inventarán dominios ni se habilitará wildcard.
- **Pendiente de integración:** el servidor y la base de datos siguen ausentes en la rama. La recuperación del servidor debe aplicar RBAC por evento y ruta, conectar `/mobile` con autenticación Firebase sin exigir rol institucional a ciudadanos, corregir el uso de `ws` indefinido y evitar exponer detalles internos de errores.


## B-2026-12-22-13 — CORS requiere configuración explícita y conexión al runtime

- **Estado:** PARCIALMENTE RESUELTO — política y pruebas implementadas; integración runtime bloqueada.
- **Implementado:** `dashboard/emergency-dashboard-master/cors_policy.js` valida `DASHBOARD_CORS_ORIGINS` como allowlist explícita de orígenes HTTP(S) canónicos. La configuración ausente/vacía, wildcard, origen opaco, URL con path/credenciales/query/fragmento, duplicados o entradas vacías lanza error para impedir arranque con política insegura.
- **Comportamiento:** origen listado → permitido; origen externo → denegado por callback; petición sin `Origin` → permitida como no-CORS (la autenticación sigue siendo obligatoria). No se configura wildcard ni credenciales CORS.
- **Validación ejecutada:** `node --check` en módulo y test, más suite aislada `tests/cors_policy.test.js`: PASS.
- **Bloqueo restante:** no hay `dashboard/emergency-dashboard-master/server.js` en la rama y no se conocen los orígenes reales de producción/desarrollo. El helper no está conectado a Express ni Socket.IO. Antes de arrancar el backend habrá que configurar la variable con los orígenes exactos y conectar el callback a ambos servidores; sin variable válida el helper falla cerrado.


## B-2026-12-22-14 — No conectar CORS a un entrypoint heredado sin proteger

- **Estado:** ABIERTO — bloquea habilitar el backend real.
- **Estado de rama comprobado:** `dashboard/emergency-dashboard-master/server.js` y `database.js` no existen en la rama de integración. El ZIP maestro contiene ambos archivos, pero su `server.js` no puede copiarse directamente.
- **Hallazgos de la fuente original:** CORS wildcard en Express y Socket.IO; diez rutas HTTP sin autenticación; namespaces `/dashboard` y `/mobile` sin middleware de autenticación; el servidor no conecta los helpers Firebase/RBAC actuales.
- **Requisito técnico CORS:** Express debe usar el callback de la política en `cors({ origin })`. Socket.IO debe usar el callback en `cors.origin` para polling HTTP y un `allowRequest(req, callback)` que consulte `Origin` con la misma allowlist para rechazar handshakes WebSocket no permitidos. El callback CORS por sí solo no filtra el transporte WebSocket.
- **Requisito de seguridad antes de escuchar:** conectar Firebase auth al namespace `/mobile`; conectar Firebase auth y rol institucional al namespace `/dashboard`; aplicar permisos RBAC por cada uno de los siete eventos Dashboard; exigir auth y permiso específico en las diez rutas HTTP; no confiar en UID/rol del cliente; corregir el handler heredado `simulate_emergency` que referencia `ws` no definido.
- **Decisión:** no publicar un `server.js` que solo cambie CORS mientras deja expuestas rutas/eventos. No iniciar ni declarar operativo el servidor hasta cubrir estas superficies.
- **Validación de esta iteración:** inspección estática de la rama y del entrypoint dentro del ZIP. No se modificó código de runtime ni se ejecutó servidor/handshake.
- **Siguiente paso:** adaptación selectiva del entrypoint con auth/RBAC y CORS integrado; usar `DASHBOARD_CORS_ORIGINS` con orígenes reales configurados por el despliegue. No inventar dominios ni copiar `emergencies.db`.


### Nota de precisión — parser Bearer Dashboard — 22/12/2026

- La inspección directa posterior detectó que `dashboard_auth.js` aún conservaba el escape doble `\\S`, pese a una anotación previa que indicaba que ya estaba corregido. Esa anotación no reflejaba el contenido real publicado.
- **Corregido ahora:** el patrón usa `\S+`; commit `e09e5fe6ab7d77e61be860586bafa6af7833b010`.
- **Validación:** prueba directa del patrón con token válido iniciado en `s`, token corto y token con sufijo: PASS. La suite completa del middleware no se ejecutó.
- Este defecto del parser queda corregido; permanece abierto el bloqueo de integrar autenticación/RBAC/CORS en el entrypoint ejecutable.


## B-2026-12-22-15 — Falta propiedad por UID para mutaciones móviles

- **Estado:** ABIERTO — bloquea publicar/habilitar el servidor integrado.
- **Fuente:** `emergency-dashboard-master/database.js` del ZIP maestro, recuperado desde Library.
- **Hecho comprobado:** la tabla `emergencies` no declara `owner_uid`; `createEmergency()` no persiste UID; `parseEmergencyFromDB()` no devuelve propietario. `getEmergencyById()` consulta únicamente por `id`.
- **Riesgo concreto:** aunque `/mobile` verifique correctamente un Firebase ID token y derive `socket.data.uid`, los handlers heredados `emergency_resolved`, `emergency_cancelled` y `location_update` localizan la emergencia solo por `emergencyId`. Un usuario móvil autenticado podría intentar mutar una emergencia de otro titular si conoce/adivina el ID.
- **Decisión de seguridad:** no conectar ni habilitar esos handlers en el servidor integrado hasta persistir `owner_uid` y verificar coincidencia entre propietario almacenado y `socket.data.uid` en cada mutación móvil. No confiar en `uid`, `ownerUid` ni roles incluidos en el mensaje del cliente.
- **Migración requerida:** añadir `owner_uid` de forma compatible para bases existentes; las filas históricas sin propietario deben quedar no modificables desde `/mobile` (sin asignación retroactiva inventada). Las emergencias creadas desde `/mobile` deben persistir el UID verificado. Los eventos administrativos seguirán autorizándose por RBAC y no por titular móvil.
- **Configuración adicional:** no se encontraron orígenes web de despliegue confirmados para `DASHBOARD_CORS_ORIGINS`. La política ya falla cerrado si falta la variable; no usar `*` ni inventar valores.
- **Validación:** inspección estática de `server.js`/`database.js` originales y middleware actual. No se ejecutaron pruebas SQLite/Express/Socket.IO integradas.
- **Siguiente tarea atómica:** migración y tests de propiedad de emergencias por UID. Solo después conectar el entrypoint completo con Firebase, RBAC y CORS.


## B-2026-12-22-15 — Integración runtime de propiedad por UID pendiente

- **Estado:** PARCIAL — primitivas y tests publicados; handlers todavía no conectados.
- **Implementado:** `emergency_ownership.js` añade `owner_uid` idempotentemente a `emergencies`, exige UID Firebase verificado al insertar, consulta por `id AND owner_uid` y actualiza con `WHERE id AND owner_uid` en una sola sentencia para evitar TOCTOU.
- **Pruebas:** suite Node de contrato con adaptador SQLite simulado PASS; prueba SQLite independiente de migración/aislamiento PASS. No se ejecutó el módulo contra `sqlite3` Node porque el paquete no está instalado en este entorno.
- **Importante:** los registros históricos reciben `owner_uid = NULL` y quedan sin acceso móvil por titularidad; no se inventa un propietario retroactivo.
- **Pendiente:** `database.js` y `server.js` siguen ausentes de la rama; el helper no está conectado al runtime. No habilitar `/mobile` ni afirmar que las mutaciones móviles están protegidas hasta integrar y probar todos los handlers con `socket.data.uid`.
- **Siguiente paso:** recuperar la capa de datos del ZIP e integrar la migración y los métodos de propiedad; adaptar handlers móviles para crear con UID autenticado y usar operaciones scoped en toda mutación.


## B-2026-12-22-16 — Publicación de adaptación local de database.js pendiente

- **Estado:** ABIERTO — la adaptación no forma parte todavía de la rama de GitHub.
- **Hecho comprobado:** la copia de trabajo existe en `/tmp/sospy-src/emergency-dashboard-master/database.js` (25.368 bytes, 755 líneas) y su prueba local en `tests/database_ownership.test.js` (2.114 bytes, 50 líneas). El directorio de trabajo no es un checkout Git.
- **Validación disponible:** sintaxis Node y prueba de contrato con adaptador SQLite simulado reportadas PASS en la iteración anterior. No hay validación con `sqlite3` Node real.
- **Limitación operativa:** las acciones GitHub disponibles escriben contenido que debe entregarse explícitamente; no existe una acción expuesta que lea directamente los archivos del contenedor de trabajo. No se debe reemplazar el archivo original de 713 líneas por una reconstrucción parcial ni afirmar que se publicó.
- **Decisión:** mantener el servidor sin habilitar. No conectar handlers móviles mientras la capa de datos con titularidad no esté publicada y revisada.
- **Siguiente tarea atómica:** establecer una vía verificable para transferir el archivo íntegro a la rama de integración, conservar el resto de los métodos de base de datos y repetir la validación. Después se abordarán los handlers.


## B-2026-12-22-16 — transferencia íntegra de database.js a GitHub

- **Estado:** ABIERTO — bloquea publicación y conexión de handlers.
- **Artefacto local:** `/tmp/sospy-src/emergency-dashboard-master/database.js`, 755 líneas; test asociado `/tmp/sospy-src/emergency-dashboard-master/tests/database_ownership.test.js`.
- **Validación local repetida:** sintaxis de ambos archivos PASS; prueba de contrato PASS con adaptador SQLite simulado. No se ejecutó con el paquete `sqlite3` real.
- **Estado remoto:** la rama `integration/backend-monitoring-e2e-2026-12-21` no contiene aún `dashboard/emergency-dashboard-master/database.js` ni `server.js`.
- **Causa concreta:** las acciones GitHub disponibles aceptan el contenido del archivo como argumento de texto, pero no pueden leer la ruta del archivo del contenedor. No existe una acción de carga desde el filesystem local en la integración disponible. Transferir manualmente el contenido completo de 755 líneas por argumento no es una vía fiable; no se publicará un archivo truncado ni una reimplementación incompleta.
- **Impacto:** los cuatro handlers móviles permanecen sin cambios; no se debe habilitar el servidor.
- **Próximo paso atómico:** obtener un mecanismo de transferencia de archivo completo hacia GitHub. Tras publicar, verificar SHA y recuperar el archivo remoto para comprobar integridad; recién entonces conectar los cuatro handlers con UID obtenido exclusivamente de `socket.data.uid`.
- **Seguridad:** `main` intacta; no hubo merge ni despliegue.


## Actualización — transferencia íntegra database.js bloqueada — 22/12/2026

- Verificación remota: `dashboard/emergency-dashboard-master/database.js` y `dashboard/emergency-dashboard-master/server.js` continúan ausentes en `integration/backend-monitoring-e2e-2026-12-21` (GitHub 404).
- Verificación local: la adaptación existe en el entorno de trabajo como `database.js`, 755 líneas, SHA-256 `72ac9dcbd0a0f9ab1bce5d8cab14535c0b4e60b4bc2ebc5bbae29d7cac522f71`; los tests de contrato previos pasaron con adaptador simulado. Esto no constituye validación contra sqlite3 Node real.
- Límite operativo confirmado: las acciones GitHub disponibles aceptan contenido UTF-8/base64 como argumento, pero no aceptan una ruta de archivo del entorno de trabajo ni pueden leer `/tmp/sospy-src/...`. No existe en las herramientas disponibles una acción de transferencia binaria/local-file hacia GitHub.
- Decisión: no reconstruir ni truncar manualmente el archivo de 25 KB, porque podría perder métodos existentes de la capa de datos. No crear un `database.js` incompleto ni declarar la publicación.
- Los cuatro handlers móviles NO se modifican todavía: requieren la capa de datos publicada y verificada para usar `socket.data.uid` en creación, lectura y mutaciones.
- Próximo paso bloqueado: habilitar un canal de carga del archivo local a la rama de integración (por ejemplo, Git push desde un entorno autenticado o carga del archivo como adjunto accesible para la integración). Después verificar SHA remoto y ejecutar pruebas reales; solo entonces adaptar los cuatro handlers.


## B-2026-12-22-01 — Validación de arranque e integración del servidor

- **Estado:** PARCIALMENTE RESUELTO; el servidor y los cuatro handlers fueron publicados en la rama de integración, pero no están desplegados.
- El namespace móvil exige Firebase ID token y el middleware fija `socket.data.uid` desde el token verificado. Los cuatro handlers usan ese UID para crear, leer y mutar emergencias; no confían en UID recibido en el payload.
- **Configuración pendiente:** `DASHBOARD_CORS_ORIGINS` debe contener la lista exacta de orígenes HTTP(S) autorizados para el Dashboard. El helper rechaza wildcard, duplicados, valores vacíos y orígenes no canónicos. No se inventan dominios.
- **Validación pendiente:** ejecutar instalación reproducible y prueba de integración con `sqlite3` Node real, además de smoke test de Firebase para los namespaces HTTP/Socket.IO.
- **Seguridad pendiente:** revisar autorización RBAC por operación del namespace Dashboard; el middleware actual valida identidad y rol permitido, pero eso no demuestra que cada evento administrativo exija el permiso mínimo correspondiente.
- **Incidencia heredada por revisar:** la fuente maestra contiene una referencia a `ws` en el flujo de simulación del Dashboard; no se corrigió en esta iteración para mantener el cambio acotado.
- **Validación realizada:** sintaxis Node y test de contrato estático de los cuatro handlers PASS. No se afirma prueba E2E ni arranque real.
- **Regla:** no desplegar ni fusionar hasta resolver los puntos anteriores y revisar el diff completo.


## Actualización 22/12/2026 — prueba aislada de runner

- Se disparó un workflow mínimo en la rama `integration/runner-health-smoke-2026-12-22`, con `runs-on: ubuntu-latest` y sin instalación de Flutter ni dependencias del proyecto.
- Run ID `51145513164`, estado observado inicialmente `queued`; aún no hay evidencia de runner asignado ni pasos ejecutados.
- La causa de las fallas anteriores sigue sin determinarse: cuota/minutos, límite de gasto, política de Actions o disponibilidad. No se atribuye todavía a ninguna de ellas.

- **Resultado del smoke test 22/12:** run `51145513164` y job `157952048532` finalizaron en `failure`; `steps=null`, `logs_url=null`; descarga de logs `404 BlobNotFound`. Incluso el job mínimo `ubuntu-latest` no produjo evidencia de ejecución. Se mantiene bloqueado por causa externa no identificada; falta comprobar facturación/políticas/estado de Actions desde configuración del propietario. No atribuirlo a Flutter ni al código de la aplicación.


## B-2026-12-22-01 — asignación de runner y posible restricción de facturación

- **Estado:** ABIERTO — bloquea la validación Flutter/Dart y el build Android en GitHub Actions.
- **Evidencia:** smoke test mínimo `51145513164`; job `157952048532`; `runner_id=0`, runner vacío, `steps=[]`, logs no disponibles (`404 BlobNotFound`).
- **Contexto:** el repositorio es privado y pertenece a `Ferreira1823`. GitHub factura Actions de repositorios privados al propietario, no al colaborador que inicia la ejecución.
- **Estado público del servicio:** GitHub Status no reportó incidentes generales de Actions el 22/12/2026.
- **Hipótesis prioritaria, no confirmada:** presupuesto/límite de gasto de Actions alcanzado, minutos incluidos agotados o restricción de facturación/cuenta del propietario.
- **Dato no accesible desde esta conexión:** consumo, presupuesto, límite de gasto y estado del medio de pago del propietario. La conexión de GitHub disponible permite administrar código/Actions, pero no consultar facturación.
- **Siguiente acción necesaria:** revisar desde la cuenta propietaria `Ferreira1823` el apartado Settings → Billing & licensing → Budgets and alerts / Actions usage; verificar presupuesto de Actions, límite de gasto, uso incluido y estado de pago. No cambiar código de la aplicación hasta recuperar un runner.


## Decisión operativa — cuenta colaboradora y presupuesto de Actions — 22/12/2026

- Las operaciones de GitHub de esta iteración se realizan con la conexión `jorgefepa1996`, que tiene permiso `push` sobre `Ferreira1823/S.O.S.-PY-FINAL`.
- Verificación actual del repositorio: propietario `Ferreira1823`, visibilidad privada, `jorgefepa1996` no es propietario ni administrador (`admin=false`, `push=true`).
- Cambiar la cuenta que inicia un workflow no cambia el propietario al que GitHub imputa el uso de Actions en un repositorio privado. Por tanto, el saldo/presupuesto de Actions de `jorgefepa1996` no se puede asumir disponible para este repositorio mientras siga perteneciendo a `Ferreira1823`.
- No se reintenta el smoke test: el run `51145513164` ya demostró `runner_id=0`, `steps=[]` y ausencia de logs. Repetirlo sin cambiar la condición de facturación/propiedad sería un reintento ciego.
- La siguiente vía técnica para usar el presupuesto de la cuenta nueva es ejecutar el proyecto desde un repositorio cuyo propietario sea `jorgefepa1996` (mediante transferencia autorizada del repositorio o una copia/migración controlada). La conexión actual no tiene permisos de administración/transferencia; no se hará una transferencia, cambio de visibilidad ni copia destructiva sin autorización del propietario.
- Hasta resolver esa condición, la compilación Android real sigue BLOQUEADA; no se declara Flutter/Dart validado.
