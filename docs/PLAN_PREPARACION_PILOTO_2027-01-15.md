# S.O.S.PY FINAL — Plan de preparación del piloto
**Fecha de referencia:** 19 de diciembre de 2026  
**Fecha objetivo de inicio:** 15 de enero de 2027  
**Responsable del plan:** Jorge Ferreira  
**Repositorio:** Ferreira1823/S.O.S.-PY-FINAL

## 1. Objetivo
Preparar una versión de piloto controlado que permita demostrar y probar el flujo esencial de una emergencia de punta a punta. La fecha del 15 de enero es una meta de preparación, no una declaración de que el sistema esté certificado ni autorizado para despacho real.

## 2. Alcance mínimo del piloto
1. **App ciudadana:** autenticación, inicio de sesión persistente según la política acordada, solicitud SOS, obtención y transmisión de ubicación, estado visible de la emergencia y cancelación/seguimiento controlados.
2. **Backend y panel de monitoreo:** recepción y persistencia de alertas, mapa y ubicación con precisión/antigüedad, cronología de eventos, roles y auditoría, asignación manual de prueba.
3. **App policial:** autenticación de agente de prueba, recepción de asignación, aceptar/en camino/en escena/finalizar, actualización de ubicación y navegación.
4. **Evidencia y perfil:** captura solo con permisos visibles y consentimiento separado por elemento; carga opcional; control de acceso y trazabilidad. Si la captura en segundo plano no está validada, se excluye del piloto.
5. **Seguridad y operación:** HTTPS en staging, cuentas de prueba, secretos fuera del repositorio, respaldo y restauración probados, monitoreo y procedimiento de incidentes.

## 3. Calendario de trabajo
| Periodo | Entrega verificable |
|---|---|
| 19–23 dic. | Recuperar y fijar la base canónica; inventario de código; instalar dependencias; reproducir pruebas existentes; registrar bloqueos. |
| 24–28 dic. | Compilar panel y app ciudadana; corregir errores bloqueantes; verificar registro, autenticación, SOS y ubicación. |
| 29 dic.–2 ene. | Completar proyecto Android de app policial; compilar; probar autenticación, recepción y ciclo de asignación. |
| 3–6 ene. | Integrar el flujo de evidencia y consentimiento dentro del alcance seguro; verificar perfiles y permisos. |
| 7–10 ene. | Pruebas E2E con backend de staging y al menos dos dispositivos; pruebas de conectividad intermitente y recuperación. |
| 11–13 ene. | Correcciones, revisión de seguridad, respaldo/restauración, documentación de operación y capacitación de participantes. |
| 14 ene. | Ensayo general, revisión de incidencias abiertas y decisión formal de habilitar o aplazar el piloto. |
| **15 ene.** | Inicio del piloto controlado únicamente si se cumplen todos los criterios de salida. |

## 4. Criterios obligatorios de salida
- Build reproducible del panel, APK ciudadana y APK policial; artefactos identificados por versión y hash.
- Flujo completo probado: ciudadano solicita SOS → backend registra → panel recibe → operador asigna → agente acepta y actualiza estados → cierre queda auditado.
- Ubicación muestra coordenadas, precisión, hora y antigüedad; errores de GPS o red no se presentan como ubicación actual.
- Pruebas de autorización: un usuario no puede consultar expedientes, evidencias o asignaciones ajenas.
- No hay secretos, tokens privados ni datos reales de ciudadanos en GitHub o registros de prueba.
- Prueba de respaldo y restauración completada.
- Procedimientos escritos para caída de red, falsa alarma, cancelación, pérdida de dispositivo y respuesta a incidentes.
- Participantes, dispositivos, datos y entorno de prueba autorizados por escrito.
- Revisión de privacidad y seguridad completada; riesgos residuales documentados y aceptados por responsables.

## 5. Funciones fuera del alcance inicial
Se mantienen como fases posteriores salvo que puedan implementarse, probarse y aprobarse sin poner en riesgo la fecha ni la seguridad:
- Integración real con 911, bases policiales, CCTV, cámaras o micrófonos institucionales.
- Consultas de antecedentes u órdenes de captura.
- Reconocimiento facial, identificación biométrica y búsquedas de personas con IA.
- Credencial QR institucional como mecanismo oficial de identidad.
- Acceso sin saldo/zero-rating con operadoras.
- Despacho operativo de emergencias reales.

Estas capacidades requieren fuente oficial, base legal, acuerdos, evaluación de impacto, controles de acceso y supervisión humana. No se simularán como integraciones existentes.

## 6. Riesgos y dependencias críticas
- Disponibilidad del código fuente integrado y de sus dependencias.
- Acceso a Flutter/Dart, Android SDK, Node.js y dependencias del panel.
- Proyecto Firebase de pruebas, identificadores de aplicación y configuración propia de cada app.
- Servidor HTTPS de staging, notificaciones y dispositivos Android físicos.
- Disponibilidad de participantes y autorización institucional para el piloto.
- Tiempo reducido por feriados y disponibilidad de colaboradores.

## 7. Estado conocido al 19 de diciembre de 2026
Los informes de auditoría existentes registran pruebas de backend/SQLite aprobadas y verificaciones estáticas. También registran que los builds Flutter y React/TypeScript, las pruebas Firebase/FCM reales y las pruebas E2E con dispositivos no estaban completados. La app policial necesitaba completar su estructura Android y configuración Firebase propia. Por tanto, la primera tarea es reproducir builds y pruebas, no asumir que existen APK listas.

En la raíz del repositorio GitHub consultada para este plan se observaron README.md y docs/. La publicación de informes no equivale a haber subido el árbol completo de código fuente. La incorporación del código integrado debe verificarse y hacerse por separado.

## 8. Regla de decisión del 14 de enero
**GO:** todos los criterios obligatorios de salida están demostrados y documentados, y el piloto tiene autorizaciones y responsables definidos.  
**NO-GO:** cualquier fallo crítico de SOS, ubicación, autenticación, autorización, auditoría, privacidad, restauración o autorización institucional implica aplazar el piloto o reducirlo a demostración técnica sin usuarios reales.

## 9. Principio rector
La seguridad y la fiabilidad prevalecen sobre la fecha. El objetivo es llegar al 15 de enero con un piloto pequeño, medible y honesto sobre sus límites; nunca poner en servicio una función que no haya sido probada.
