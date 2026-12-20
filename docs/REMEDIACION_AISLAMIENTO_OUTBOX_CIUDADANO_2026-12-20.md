# Remediación del aislamiento de identidad del outbox ciudadano — 2026-12-20

## Estado
Hallazgo reproducido por inspección estática del flujo; corrección de código todavía pendiente. Este documento no declara el defecto resuelto.

## Defecto exacto
La app ciudadana guarda todos los mensajes SOS pendientes bajo la clave global `pending_critical_messages` en SharedPreferences. La cola no tiene ámbito de UID Firebase ni de servidor. El cierre de sesión limpia algunos datos de usuario, pero no elimina ni pone en cuarentena esta cola. Al reconectar, el transporte usa el socket autenticado vigente. El backend deriva el propietario del UID autenticado de ese socket. Por ello, un evento encolado por A puede salir por la sesión de B y quedar atribuido a B.

No es principalmente duplicación de código. Es una falla de modelado de propiedad: el evento persistido no conserva una frontera de identidad que el transporte pueda verificar.

## Solución obligatoria
1. Crear un repositorio de outbox ciudadano con almacenamiento seguro y clave versionada derivada de servidor + UID autenticado; no aceptar UID arbitrario proporcionado por el payload.
2. Cada sobre persistido debe incluir `ownerUid`, `serverScope`, `messageId`, `emergencyId`, tipo, payload y fecha. Validar antes de encolar, leer, enviar y confirmar ACK que el UID de Firebase actual y el servidor coinciden con el propietario y ámbito del sobre.
3. Mantener la cola global v1 (`pending_critical_messages`) en cuarentena. No migrarla automáticamente a la primera cuenta que inicie sesión y no enviarla bajo una identidad nueva. Recuperación solo mediante una asociación de propietario verificable o un flujo explícito de recuperación que no atribuya el SOS a otra cuenta.
4. En logout, bloquear nuevos flush, cancelar/desconectar el transporte y cambiar el contexto autenticado antes de cualquier envío posterior. No borrar silenciosamente eventos pendientes.
5. El ACK debe eliminar solo el mensaje que coincida con messageId + emergencyId + ownerUid + serverScope.
6. Segregar también estado de emergencia activa, contactos, perfil y metadatos de evidencia por UID cuando contengan información personal. El listado y las acciones de carga deben filtrar por el UID autenticado. No eliminar archivos/evidencias pendientes al cambiar de cuenta.
7. Evitar dos implementaciones paralelas de la cola. Un único repositorio debe poseer serialización, deduplicación, orden FIFO, aislamiento, ACK y cuarentena; los servicios de conectividad y segundo plano deben invocarlo, no duplicar su lógica.

## Pruebas de aceptación bloqueantes
- A encola SOS offline, cierra sesión, B inicia sesión y recupera Internet: B no ve, envía ni confirma mensajes de A.
- A vuelve a iniciar sesión en el mismo servidor: solo recupera su cola propia.
- A inicia sesión en servidor X y luego en servidor Y: la cola de X no se envía a Y.
- El ACK de B o de otro emergencyId no elimina mensajes de A.
- Dos enqueues simultáneos no pierden mensajes; la ubicación puede actualizarse sin reemplazar la activación SOS original.
- El flush en curso durante logout no puede continuar usando una sesión nueva.
- El registro v1 global se mantiene en cuarentena y nunca se atribuye automáticamente a B.
- Los datos/evidencias locales de A no aparecen ni pueden subirse desde la sesión de B.

## Secuencia de implementación
1. Inspeccionar todos los consumidores de `getPendingCriticalMessages`, `savePendingCriticalMessages`, `enqueueCriticalMessage` y `acknowledgeCriticalMessage`, incluidos servicios de conectividad, segundo plano y logout.
2. Implementar repositorio versionado con almacenamiento seguro, propietario inmutable y servidor normalizado.
3. Adaptar todos los consumidores a una única API de flush que reciba/verifique la identidad autenticada actual.
4. Implementar cuarentena de v1 y migración segura solo de eventos cuyo propietario pueda probarse.
5. Adaptar ACK y logout para cerrar carreras de sesión.
6. Añadir pruebas unitarias de repositorio y pruebas de integración de cambio de cuenta/servidor.
7. Ejecutar `flutter analyze`, `flutter test` y builds Android/iOS en runners con Flutter. Hasta entonces, no marcar la corrección como validada.

## Límite de esta entrega
Se registró el diagnóstico y el diseño de remediación en la rama de auditoría. No se cambió el contrato de los servicios de autenticación/conectividad a ciegas: sus archivos y todos sus consumidores deben inspeccionarse juntos antes de cambiar las firmas públicas. No se debe fusionar a `main` hasta completar pruebas y revisión.
