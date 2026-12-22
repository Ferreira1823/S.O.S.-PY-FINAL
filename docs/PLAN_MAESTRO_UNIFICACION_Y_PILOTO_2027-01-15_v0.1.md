# S.O.S.PY FINAL — Plan Maestro de Unificación y Piloto Controlado

**Versión:** 0.1 — borrador técnico de continuidad  
**Fecha de corte:** 20/12/2026  
**Titular y responsable del plan:** Jorge Ferreira  
**Repositorio maestro:** `Ferreira1823/S.O.S.-PY-FINAL`  
**Objetivo de piloto controlado:** **15/01/2027**

> Este plan integra las decisiones y desarrollos ya existentes. No reemplaza el trabajo previo ni propone reconstruir el producto desde cero. Los archivos originales, el historial Git y las diferencias entre fuentes deben conservarse.

## 1. Propósito

Consolidar la fuente maestra de S.O.S.PY FINAL y cerrar las brechas técnicas, operativas, de seguridad e institucionales para una demostración/piloto controlado de extremo a extremo. La fecha del 15 de enero de 2027 es un objetivo condicionado, no una autorización para operar emergencias reales ni una certificación de producción.

## 2. Arquitectura oficial: cinco componentes

1. **Aplicación ciudadana:** identidad y perfil, permisos, activación SOS, ubicación, estado de emergencia, contactos y evidencias voluntarias.
2. **Centro de monitoreo:** backend, panel web, recepción y cronología de alertas, mapa, operadores, roles, auditoría y asignación manual.
3. **Aplicación policial:** autenticación institucional de prueba, recepción de asignaciones, estados operativos, ubicación y navegación autorizada.
4. **S.O.S.PY AI:** asistencia contextual a operadores autorizados, fuentes verificables, trazabilidad y revisión humana.
5. **Servidores y base de datos:** API, persistencia, sesiones, colas, notificaciones, almacenamiento de evidencias, migraciones, respaldos, monitoreo y recuperación.

La identidad de marca visible se mantiene como **S.O.S PY FINAL — JORGE FERREIRA**. Los identificadores técnicos, rutas, paquetes, clases y contratos se conservan hasta revisar dependencias y compatibilidad.

## 3. Flujo funcional de referencia

1. La persona inicia una solicitud SOS desde la app ciudadana.
2. El evento queda registrado de forma idempotente y persistente antes de depender de GPS o conectividad.
3. La app transmite ubicación con coordenadas, precisión, hora y antigüedad; si no hay red, conserva la cola y reintenta sin duplicar.
4. El backend autentica, autoriza y registra la cronología del incidente.
5. El panel muestra el mismo identificador, estado y calidad de ubicación al operador autorizado.
6. El operador revisa y confirma manualmente cualquier asignación; una recomendación automática nunca despacha por sí sola.
7. La app policial recibe únicamente los datos mínimos de la asignación autorizada y permite aceptar/actualizar estados según permisos.
8. Evidencias seleccionadas por el ciudadano permanecen locales hasta que el ciudadano autoriza cada carga; cada acceso y transferencia queda trazado.
9. El cierre queda registrado en el expediente y se comunica solo a las cuentas autorizadas vinculadas al incidente.

## 4. Siete bloques de cierre

| Bloque | Alcance que se conserva | Criterio de cierre |
|---|---|---|
| 1. Fuente maestra y regresión | ZIP acumulado, cambios privados 11.2, ramas GitHub, migraciones, historial y pruebas | Inventario completo, hashes verificados, diffs semánticos aprobados, conflictos resueltos y CI reproducible |
| 2. Backend y monitoreo | Node, TypeScript/React, Socket.IO, SQLite, SOS, sesiones, RBAC, cronología, asignaciones, backups | Build/test limpios; carga, reinicio, aislamiento y restauración probados en staging |
| 3. App ciudadana | Flutter, autenticación, SOS, GPS, cola/outbox, ACK, biometría local, permisos y evidencias | Analyze/test/build Android e iOS; pruebas con red intermitente, reinicio, permisos y dos dispositivos |
| 4. App policial | Flutter, identidad de agente, asignaciones, estados, outbox cifrado, ubicación y navegación | Plataformas nativas completas, builds Android/iOS, FCM, revocación y pruebas de dos cuentas/agentes |
| 5. Servicios de prueba | Firebase Auth/Admin/FCM/Storage, HTTPS, APNs y proveedores autorizados | Proyecto de staging institucional, reglas y secretos seguros, pruebas de integración y consentimiento |
| 6. Seguridad, continuidad y operación | Sesiones, privacidad, auditoría, backups, restauración, dependencias, monitoreo y respuesta a incidentes | Sin vulnerabilidades críticas/altas no aceptadas, pentest/revisión, restauración demostrada y runbooks aprobados |
| 7. Integración institucional y piloto | 911, operadoras, organismos, participantes, roles y protocolo | Acuerdos, permisos, responsables, alcance de piloto, soporte y autorización escrita |

## 5. Reglas no negociables

- Preservar todo código útil y los archivos históricos; no sustituir carpetas completas ni aplanar el historial.
- No publicar secretos, tokens, contraseñas, certificados, keystores, datos ciudadanos ni configuraciones Firebase privadas.
- La identidad biométrica local no reemplaza la validación institucional ni almacena CI/contraseñas.
- El consentimiento de ubicación, audio, video y carga de evidencias debe ser explícito, granular, informado y revocable.
- No activar cámara o micrófono de forma remota/encubierta.
- La IA es apoyo al operador: no decide despacho, detención, identificación concluyente ni cierre de incidentes.
- La recomendación de móviles y la asignación son operaciones separadas; la asignación requiere permiso y confirmación humana.
- No presentar 911, CCTV, bases policiales, organismos externos, zero-rating o servicios de operadoras como integrados hasta contar con API/acuerdo, permiso y prueba verificable.
- La calidad de GPS debe incluir precisión y antigüedad; una ubicación vieja no se presenta como actual.
- La seguridad y fiabilidad prevalecen sobre la fecha objetivo.

## 6. Estado de evidencia al 20/12/2026

### Evidencia reproducida en el ZIP base
- Integridad ZIP: PASS (574 entradas, 481 archivos).
- Sintaxis backend Node: PASS.
- Pruebas Node: PASS (19 archivos de prueba ejecutados por el script).
- SQLite: PASS (10 scripts).
- TypeScript/React build: no ejecutado en este entorno por dependencias ausentes.
- Flutter analyze/build: no ejecutado en este entorno por SDK ausente.

### Resultados comunicados en el informe privado de Richard (11.2)
El informe declara: 34 casos Node; 10 suites SQLite, 6 restauraciones y 7 controles estáticos; 2 pruebas Jest y build React con advertencias; cinco grupos E2E locales; 8 pruebas Flutter ciudadanas y 5 policiales; auditoría npm con 76 avisos, incluidos 15 altos. También informa scaffold iOS policial generado, pendiente de Xcode y validación real. Estos resultados se registran como evidencia reportada, no como reproducción independiente de esta sesión.

### Diferencia de fuentes pendiente
El ZIP base y GitHub tienen 50 rutas comunes, 431 rutas solo en el ZIP y 41 rutas solo en GitHub. La comparación de hashes Git confirma 23 pares idénticos y 27 pares con contenido distinto; estos 27 requieren diff semántico. Se detectó que la versión inicial de `storage_service.dart` en GitHub persistía CI/contraseña biométrica en preferencias. La rama de auditoría ya incorpora la migración que elimina esas claves heredadas, elimina los métodos de persistencia de credenciales y serializa las operaciones de outbox; también se agregó prueba Flutter para migración, concurrencia, ACK y deduplicación. El código está comprometido, pero la validación Flutter/CI sigue pendiente. El outbox policial de GitHub ofrece confirmación individual por ID de evento; el ZIP solo devuelve contadores agregados. Ambas fuentes visibles usan almacenamiento v1 y limpieza de cola al cerrar sesión, mientras el informe 11.2 describe v2 cifrado segregado por identidad/servidor. La solución final debe preservar el ACK individual de GitHub y conciliarlo con el aislamiento cifrado v2 de 11.2. El archivo fuente 11.2 identificado por SHA-256 `7fbf3e9c3938ac8e2cb90c035d2989f73a6bb82ffbd6656aa6b79ef26c6393db` aún no está disponible para comparación binaria; no se reconstruyen sus cambios a partir del informe.

### Corrección técnica incorporada después del corte de inventario

En la rama `integration/unification-audit-2026-12-20` se actualizaron `mobile/panic_button_flutter-master/lib/services/storage_service.dart` y `mobile/panic_button_flutter-master/test/services/storage_service_outbox_test.dart`. La corrección elimina credenciales biométricas heredadas, serializa mutaciones del outbox ciudadano y permite ACK vinculado al identificador de emergencia. La prueba cubre migración, concurrencia, ACK y actualización idempotente de ubicación. GitHub Actions se disparó y se reintentó, pero los jobs terminaron sin runner/pasos registrados ni logs disponibles; por ello no se marca como PASS.

## 7. Calendario de preparación al 15/01/2027

| Periodo | Entrega verificable |
|---|---|
| 20–23 dic. | Recuperación de ramas/historial, inventario de fuentes, verificación de hashes y decisión de fuente canónica |
| 24–28 dic. | Build del panel y app ciudadana; corregir bloqueos; validar registro, autenticación, SOS y ubicación |
| 29 dic.–2 ene. | Completar plataforma Android policial y validar ciclo de asignación |
| 3–6 ene. | Integrar evidencia/perfil y consentimiento dentro del alcance seguro |
| 7–10 ene. | E2E en staging con al menos dos dispositivos; conectividad intermitente y recuperación |
| 11–13 ene. | Seguridad, restauración, correcciones, runbooks y capacitación |
| 14 ene. | Ensayo general, revisión de incidencias y decisión formal GO/NO-GO |
| **15 ene.** | Inicio de piloto controlado únicamente si todas las puertas están aprobadas |

## 8. Puertas de aceptación del piloto

- **G1 SOS:** persistencia, ACK, reconexión y ausencia de pérdida/duplicación demostrados en Android/iOS.
- **G2 Monitoreo:** mismo ID, hora, coordenadas, precisión y antigüedad visibles en backend/panel.
- **G3 Despacho:** asignación manual, permiso válido y auditoría; nunca asignación autónoma por IA.
- **G4 Policía:** agente vinculado, estados secuenciales y aislamiento entre cuentas.
- **G5 Privacidad:** mínimo privilegio, consentimiento, control de evidencia y retención aprobada.
- **G6 Continuidad:** backup restaurable, health checks, monitoreo y procedimiento de contingencia.
- **G7 Operación:** capacitación, responsables, soporte, escalamiento y autorización institucional escrita.

### NO-GO automático
Pérdida/duplicación de SOS; autorización incorrecta; GPS engañoso; exposición de evidencia/datos; backup no restaurable; secreto expuesto; vulnerabilidad crítica; ausencia de consentimiento o autorización institucional. Cualquier fallo de este tipo obliga a aplazar el piloto o limitarlo a una demostración técnica sin usuarios reales.

## 9. Fuera del piloto inicial salvo aprobación y validación independiente

Integración real 911, CCTV, bases policiales, antecedentes/órdenes, reconocimiento facial, QR institucional, zero-rating, despacho operativo real y captura de audio/video en segundo plano no validada. Requieren base legal, acuerdos, fuente oficial, evaluación de impacto, pruebas y supervisión humana.

## 10. Próxima secuencia de ejecución

1. Completar diff semántico de los 27 pares con contenido distinto; registrar 23 pares idénticos como verificados.
2. Incorporar el paquete 11.2 en cuanto se disponga de su fuente binaria y verificar su hash.
3. Clasificar los 431 archivos del ZIP y conservar los 41 archivos exclusivos de GitHub.
4. Resolver diferencias por módulo, manteniendo regresiones y trazabilidad.
5. Construir la rama de fuente maestra saneada y ejecutar CI.
6. Ejecutar builds/tests en toolchain fijada (el informe 11.2 cita Node 24 y Flutter 3.50.3), más pruebas de dispositivos.
7. Actualizar esta versión 0.1 a Plan Maestro aprobado solo con matriz requisito→archivo→prueba→evidencia→responsable y gates cerrados.

**Estado:** plan maestro de trabajo en borrador; no es certificación, autorización institucional ni declaración de producción.


## 8. Bitácora de ejecución — 21/12/2026

- Se corrigió la ubicación de tres pantallas restauradas: su ubicación canónica es `mobile/panic_button_flutter-master/lib/screens/`. Se eliminaron las copias que inicialmente habían quedado fuera del proyecto Flutter.
- Se incorporaron en la ruta canónica `evidence_settings_screen.dart`, `about_screen.dart` y `privacy_security_screen.dart`.
- Se incorporó `login_screen.dart` en la ruta canónica. Integra autenticación mediante `AuthService`, recuperación de contraseña mediante la función ya existente, desbloqueo biométrico de una sesión persistida y navegación a perfil obligatorio o inicio.
- Se revisaron desde GitHub las APIs existentes usadas por la pantalla: `AuthService.login`, `resumeSessionAfterBiometric`, `sendPasswordResetEmail`, `StorageService.userProfile` y las rutas de `main.dart`.
- Validación: lectura de archivos y compatibilidad estática de nombres/rutas comprobadas por inspección. Flutter/Dart SDK no está disponible; analyze, tests y build siguen PENDIENTES. No se declara compilación.
- La rama de trabajo sigue siendo `integration/backend-monitoring-e2e-2026-12-21`; no se modificó `main`, no se fusionó ni desplegó.
- Próxima tarea atómica: recuperar e incorporar la pantalla de registro en la ruta canónica y verificar su contrato con `AuthService.register`.


### Registro ciudadano — 21/12/2026

- Se recuperó y creó `mobile/panic_button_flutter-master/lib/screens/register_screen.dart` en la ruta canónica del proyecto Flutter (commit `17b7fc9618390e67973ac9332da4e8a98ec635d4`).
- La pantalla usa el contrato existente de `AuthService.register`: CI, nombre completo, correo, teléfono, nombre/teléfono de emergencia y contraseña. Normaliza puntos/espacios de la CI antes del envío y valida campos, correo y confirmación de contraseña.
- Se conserva la consulta ciudadana existente `AuthService.lookupCitizen` y la importación opcional del contacto de emergencia con `flutter_contacts` y `permission_handler`, dependencias presentes en `pubspec.yaml`.
- Verificación estática posterior a la escritura: PASS en 8 comprobaciones (clase/pantalla, método de registro, siete argumentos requeridos, consulta ciudadana, ruta `/register`, dos dependencias y cuatro imports). La pantalla fue releída desde GitHub.
- Límite real: Flutter/Dart SDK no está disponible en este entorno; no se ejecutó `dart format`, `flutter analyze`, pruebas ni build. La validación estática no equivale a compilación ni a prueba de Firebase. La consulta externa de CI depende del servicio de terceros y no fue probada en vivo.
- No se modificó `main`, no se fusionó ni desplegó. La rama de trabajo continúa `integration/backend-monitoring-e2e-2026-12-21`.
- Próxima tarea atómica: recuperar la pantalla de perfil ciudadano y verificar su constructor/contrato con el flujo de registro y el login antes de integrarla.


### Perfil ciudadano — bloqueo registrado 21/12/2026

- Se verificó el contrato de autenticación y la pantalla de registro ya integrada. El login navega a `ProfileScreen(isMandatory: true)` cuando no existe perfil local.
- La pantalla `mobile/panic_button_flutter-master/lib/screens/profile_screen.dart` no está presente en la rama de trabajo ni en las ramas históricas consultadas. La copia V4 referida en el inventario no está disponible en el sistema de archivos de esta sesión.
- Se registró el bloqueo B-2026-12-21-01 en `BLOQUEOS.md`. No se creó una pantalla sustituta ni se inventaron APIs: se requiere recuperar el archivo original/ZIP o identificar una rama/commit que lo contenga.
- No se modificó `main`, no se fusionó ni desplegó. La tarea queda detenida hasta recuperar la fuente.
- El avance global verificable se mantiene conservadoramente en 45%; no se aumenta por cambios estáticos sin analyze/build ni pruebas en dispositivos.


### Aislamiento de perfil local al cerrar sesión — 21/12/2026

- Se corrigió `StorageService.clearUserData()` para eliminar también `user_profile` de la sesión saliente, además de contactos e identificadores/tiempos SOS locales. La cola crítica particionada y los archivos de evidencia no se modifican en esta operación.
- Se agregó `test/services/storage_service_identity_test.dart` con dos casos: eliminación de perfil/contactos/estado SOS y preservación de configuración del dashboard/preferencia biométrica.
- Commits: implementación `90cfad256ae0980cee0d2973f6ff3bdc19518d6c`; pruebas `779f1582331920f7e1a6c905499636b8d849e766`.
- Validación: revisión estática del cambio y del test en GitHub. Flutter/Dart SDK no disponible; los tests aún no fueron ejecutados. No se declara PASS de ejecución.
- No se modificó `main`, no hubo merge ni despliegue.
- Próxima tarea independiente: revisar el ciclo de cierre de sesión y el enrutamiento para asegurar que una sesión saliente no conserve vistas/estado en memoria; requiere inspección de navegación antes de tocar código.
