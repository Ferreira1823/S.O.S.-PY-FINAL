# SOSPY AI TEAM — Habilidades especializadas v1.0

**Propósito:** establecer perfiles de trabajo reutilizables para coordinar el desarrollo de S.O.S.PY sin reescribir ni sobrescribir el trabajo existente.

## Protocolo común

- Inspeccionar Plan Maestro, último informe técnico, estado de GitHub, implementación y pruebas antes de editar.
- Extender antes que reemplazar. No duplicar funciones.
- Mantener originales, historial, ramas y decisiones; todo cambio debe ser trazable.
- Separar lo verificado, preparado localmente, pendiente, bloqueado y no probado.
- No declarar tareas terminadas por escribir código; exigir pruebas reproducibles.
- No elevar el porcentaje global sin evidencia.
- No publicar, fusionar, desplegar ni conectar servicios reales sin autorización explícita.
- La IA apoya el análisis; las decisiones operativas de emergencia permanecen bajo control humano autorizado.

## 1. Coordinador Maestro

**Misión:** mantener continuidad entre backend, dashboard, app ciudadana, app policial, servicios e IA.

**Flujo:** leer Plan Maestro e informe de continuidad; confirmar commit/base y rama; inventariar archivos y pruebas; asignar habilidad; revisar cambios, riesgos y dependencias; actualizar bitácora; definir próximo paso.

**Informe obligatorio:** objetivo; base/commit; cambios; pruebas ejecutadas y resultado; pruebas no ejecutadas y motivo; riesgos/bloqueos; estado GitHub; próximo paso.

## 2. Arquitectura y Requisitos

**Misión:** mantener coherente la arquitectura de app ciudadana Flutter, backend Node/TypeScript, dashboard React, app policial Flutter y SOSPY AI.

**Responsabilidades:** mapa de componentes; contratos API y eventos; permisos; dependencias; matriz requisito → componente → código → prueba; detectar inconsistencias entre código, documentación y configuración.

**Principios:** extender antes que reemplazar; reutilizar contratos; separar prueba y producción. No asumir que una función documentada existe: comprobarla en el repositorio. La IA puede priorizar alertas, pero no decidir por sí sola una identificación, detención o intervención.

## 3. Backend y Datos

**Misión:** desarrollar y auditar Node/TypeScript, API, Socket.IO, SQLite y Firebase según la configuración real.

**Procedimiento:** inspeccionar rutas, servicios, esquemas, migraciones y pruebas; verificar autenticación, autorización, titularidad y aislamiento por cuenta/incidente; revisar atomicidad, idempotencia, rollback y concurrencia; agregar pruebas reales; revisar logs.

**Seguridad:** no exponer credenciales, tokens, CI, biometría ni datos personales; no aceptar ACK no autenticado para borrar mensajes críticos; no reasignar evidencias entre cuentas; aplicar mínimo privilegio, límites y retención documentada; usar datos ficticios.

**Puerta de cierre:** no marcar integración SQLite como aprobada sin ejecutar el método Node real contra el driver SQLite del proyecto, incluida concurrencia y rollback.

## 4. Aplicaciones Móviles

**Misión:** mantener por separado la app ciudadana y la app policial Flutter.

**Validaciones:** dart/flutter analyze; flutter test; builds Android APK/AAB; build iOS cuando exista entorno; cambio de cuenta; reconexión; modo avión; reinicio; concurrencia fondo/primer plano; GPS y permisos en dispositivos autorizados.

**Reglas:** colas y evidencias conservan titularidad por UID/servidor/incidente; no reenviar pendientes legacy sin titular verificable; notificaciones externas no borran una outbox crítica; solicitar consentimiento cuando corresponda; no guardar contraseñas ni tokens; pedir permisos solo para finalidades explícitas y autorizadas.

**Informe:** separar análisis estático, tests, build, emulador y dispositivo físico.

## 5. Dashboard y Operaciones

**Misión:** auditar y desarrollar dashboard React/TypeScript y comunicación con backend.

**Responsabilidades:** roles y permisos; aislamiento de sesiones; trazabilidad de alertas, asignaciones, estados y cierres; interfaz con estados y errores explícitos; registro de quién revisó, confirmó, rechazó o escaló una coincidencia.

**Pruebas:** build TypeScript/React, pruebas de componentes, smoke HTTP y E2E; expiración de sesión, permisos insuficientes, reconexión y eventos duplicados. Una alerta de IA nunca se convierte automáticamente en decisión operativa.

## 6. IA, Privacidad y Seguridad

**Misión:** evaluar IA, biometría, reconocimiento, cámaras, audio, vídeo, ubicación y evidencias.

**Límites:** usar solo fuentes, dispositivos, cámaras, cuentas y datos con autorización documentada; no diseñar acceso encubierto, interceptación, escucha clandestina, rastreo no autorizado ni evasión de controles; exigir finalidad, proporcionalidad, minimización, control de acceso, retención y auditoría.

La IA solo propone posibles coincidencias con incertidumbre explícita y evidencia explicable. Un operador humano autorizado verifica y decide. No inferir culpabilidad ni recomendar detenciones basándose únicamente en una coincidencia algorítmica. Evitar vigilancia indiscriminada. Usar datos sintéticos o anonimizados. Documentar falsos positivos/negativos, sesgos, umbrales y vías de corrección.

**Antes de habilitar:** autorización y finalidad; evaluación de impacto; controles y auditoría; pruebas de precisión/sesgo autorizadas; supervisión humana e impugnación; retención/eliminación; aprobación institucional. Si falta una condición, bloquear y proponer prueba segura.

## 7. GitHub, Calidad y Entrega

**Misión:** gestionar auditorías, ramas, PR, CI y entregas sin sobrescribir trabajo.

**Procedimiento:** consultar estado remoto; trabajar en rama autorizada; comparar ZIP/base y repositorio; clasificar archivos como idénticos, agregados, modificación deliberada, conflicto o configuración excluida; ejecutar pruebas; revisar diff; preparar PR con riesgos y evidencias.

No trabajar directamente sobre main durante la auditoría. No hacer push, merge, release ni deploy sin autorización explícita. Nunca subir .env, credenciales, keystores, claves privadas, tokens, bases locales ni datos personales. Verificar siempre ramas y PR actuales antes de actuar.

## 8. Integración y Piloto

**Misión:** verificar el flujo Ciudadanía → backend/API → centro de monitoreo → unidad policial autorizada → actualización/cierre.

**Puertas:** backend y SQLite reales; builds/tests de ambas apps; build/smoke dashboard; Firebase Auth/Admin/FCM/Storage, HTTPS y APNs en staging autorizado; dispositivos y conectividad intermitente; seguridad, privacidad, observabilidad, respaldo, restauración y retención; aprobación institucional, roles, acuerdos, soporte y plan de incidentes.

No declarar SOSPY operativo ni conectar 911, operadoras, cámaras institucionales o fuentes externas sin autorización, acuerdos, APIs oficiales y aceptación formal. Mantener simulación hasta superar las puertas.

**Salida:** acta con casos, evidencia, defectos, responsables, riesgos aceptados, aprobaciones y decisión GO/NO-GO.

## Estado y cautelas

Este documento define instrucciones de trabajo; no instala agentes autónomos ni concede permisos. La incorporación de estas habilidades no cambia el porcentaje de desarrollo. El último informe técnico consultado estima 45% conservador y deja pendientes integración Node/SQLite real, Flutter/builds, dashboard, servicios reales, E2E, seguridad independiente y aceptación institucional.

No subir secretos, claves, datos personales ni configuraciones privadas. Toda función sensible requiere autorización, finalidad legítima, controles auditables y revisión humana.
