# Auditoría de trazabilidad de S.O.S.PY FINAL — 2026-12-19

## Alcance y criterio

Esta auditoría registra lo que existe en la copia de trabajo integrada y distingue implementación presente, pruebas automatizadas, validación pendiente y publicación remota. No declara producción ni certificación.

Fuente principal de trabajo: `SOS.PY_FINAL_PAQUETE_INTEGRADO_FASES_1_A_6_2026-12-19.zip`.
Fuentes de contraste: `emergency-dashboard-master.zip` y `panic_button_flutter-master.zip`.
Los ZIP originales se conservaron sin modificarlos; las modificaciones se aplicaron a una copia de trabajo.

## Trazabilidad de fases

| Fase / bloque | Contenido identificado en la fuente | Estado comprobable |
|---|---|---|
| Fase 1 | Fiabilidad SOS, cola persistente, reintentos y ACK | Código y documentación presentes; pruebas automatizadas parciales aprobadas. |
| Fase 2 | Seguridad inicial del panel, tokens y rutas | Código/documentación presentes; requiere revisión de despliegue y configuración real. |
| Fase 3 | Roles y permisos | Código/documentación presentes; pruebas Node de RBAC aprobadas. |
| Fase 4 | Usuarios institucionales y persistencia SQLite | Código/documentación presentes; pruebas SQLite aprobadas. |
| Fase 5 | Identidad móvil, Firebase ID token, propiedad de emergencias y ubicación | Implementación y documentos presentes; requiere Firebase institucional real y pruebas de dispositivos. |
| Fase 5B–5D | Calidad de ubicación, recuperación, SOS en segundo plano y búsqueda responsable | Documentación y código relacionados presentes; comportamiento real Android/iOS pendiente de validación. |
| Fase 6, pasos 1–6 | Compatibilidad/permisos, flujo SOS, expediente cronológico y conexión al monitoreo | Documentos presentes; no equivalen a validación completa de dispositivos. |
| Fase 6, pasos 7–14 | Móviles, asignaciones, app policial, sincronización, mapa, despacho, transacciones, FCM y GPS de patrullaje | Backend y módulos parciales presentes; app policial aún carece de scaffolds nativos completos. |
| Fase 6, pasos 15–18 | Captura local, carga con consentimiento, perfil/expediente y navegación policial | Código/documentos presentes; pruebas de hardware, iOS y ciclo integral pendientes. |
| Fase 6, pasos 19–21 | Asistente IA, reproducción privada de evidencia y voz manual | Implementación/políticas presentes; conexión real a proveedor y validación institucional pendientes. |
| Fase 6, pasos 22–28 | Canal policial autenticado, health checks, backups, hardening HTTP y migraciones | Código/documentos presentes; requieren entorno institucional, operación y recuperación probadas. |
| Fase 6, paso 29 | No aparece README de paso 29 en el paquete revisado | Hueco de numeración a aclarar; no se presume que sea una funcionalidad omitida sin revisar el historial de decisiones. |
| Fase 6, pasos 30–37 | Recomendación de móviles, streaming de evidencias, matriz de autorización, backups/migraciones, frescura de fuentes y contexto IA | Documentos y código referenciado presentes; pruebas automatizadas específicas aprobadas según el script local. |
| Fase 6, identidad/credencial QR/consentimiento | Especificación de identidad, OCR con confirmación, QR temporal, consentimiento de voz y límites de IA | Especificación documentada; no afirmar OCR/biometría/validación oficial ni QR productivo como integraciones ya operativas. |

## Comparación de archivos entre originales y copia integrada

Los conteos de comparación previamente ejecutados, excluyendo directorios generados, fueron:

- Dashboard: 119 archivos de referencia, 198 en copia integrada; 101 idénticos, 17 modificados, 1 no incluido (`emergencies.db`, excluida intencionalmente) y 80 adicionales.
- App ciudadana: 207 archivos de referencia, 212 en copia integrada; 185 idénticos, 22 modificados, ninguno faltante y 5 adicionales.

Estos conteos no demuestran por sí solos que las diferencias sean correctas. Las 17 modificaciones del dashboard y las 22 de la app ciudadana requieren revisión de diff por archivo y clasificación (cambio deliberado, generado, configuración, corrección o posible regresión).

## Pruebas ejecutadas en la copia de trabajo

- Backend: sintaxis aprobada.
- Node: 21 pruebas aprobadas, incluidas autorización, rutas, políticas IA, evidencias, salud, límites, flujo policial, tiempo real y recomendaciones de unidades.
- SQLite: 10 pruebas aprobadas, incluidas esquemas, transacciones, integridad, backups, migraciones e integración.
- Dashboard TypeScript: omitido porque faltan dependencias instaladas.
- Flutter analyze/build: omitido porque Flutter/Dart no están instalados en el entorno.
- No se ejecutaron pruebas end-to-end con Firebase institucional, dispositivos Android/iOS, cámaras/micrófonos físicos, operadores reales ni centro 911.

## Bloqueos técnicos actuales

1. La app policial tiene archivos Dart y configuración declarativa, pero no proyectos nativos Android/iOS completos. Se preparó `scripts/bootstrap-police-platforms.sh`; no pudo ejecutarse porque no hay Flutter SDK instalado.
2. No se generaron APK ni IPA.
3. No se completó el build React/TypeScript del panel por falta de dependencias.
4. La configuración Firebase institucional y credenciales privadas deben suministrarse de forma segura por el titular institucional; no deben subirse al repositorio.
5. Integraciones oficiales 911, CCTV, Ministerio de la Mujer, MINNA, CONATEL y bases policiales no se deben presentar como conectadas sin contratos, permisos, APIs y pruebas verificables.
6. La publicación íntegra del código fuente sigue pendiente: la rama GitHub de integración contiene documentación y scripts de preparación, no el árbol completo dashboard/mobile.
7. La app ciudadana y la policial requieren validación específica Android e iOS; permisos y tareas en segundo plano no se consideran equivalentes entre plataformas.

## Requisitos adicionales del titular que deben conservarse

- Cinco componentes: app ciudadana; centro de monitoreo 911; app policial; S.O.S.PY AI; servidores/base de datos. Evidencia y perfiles atraviesan estos componentes.
- Alcance Android e iOS para ambas apps, además del panel web.
- Evidencia elegida previamente por el ciudadano, grabación local, duración hasta detener, carga por archivo solo si el usuario acepta y visualización en su perfil.
- La declaración de consentimiento debe personalizarse con datos confirmados del documento y ser leída por el ciudadano; consentimiento para ubicación, audio, video y carga debe ser granular y revocable.
- La IA es apoyo a operadores autorizados, con fuentes, trazabilidad y supervisión humana; no toma decisiones autónomas de despacho, detención o identificación concluyente.
- Acceso sin saldo requiere acuerdo formal con CONATEL/operadoras; no se simula ni se promete como función ya habilitada.
- El piloto objetivo es 15 de enero de 2027, sujeto a superar los bloqueos y pruebas de seguridad.

## Próximas acciones técnicas

1. Hacer diff semántico archivo por archivo de los 17 cambios de dashboard y 22 de app ciudadana; confirmar cada archivo agregado/eliminado.
2. Auditar el paquete completo por requisitos de los cinco componentes y mantener una matriz requisito → archivo → prueba → estado.
3. Instalar dependencias reproducibles del dashboard y ejecutar build/test en entorno limpio.
4. Preparar Flutter SDK y generar scaffolds nativos Android/iOS de la app policial sin sobrescribir código.
5. Ejecutar analyze/build de ambas apps, resolver errores y probar flujos integrales en dispositivos.
6. Publicar el árbol completo de fuentes a la rama de integración del repositorio del titular y verificar paths/commit; no mezclar secretos ni datos de prueba.
7. Solo después, preparar piloto controlado y revisión institucional/legal.

## Conclusión

La fuente integrada contiene una cantidad sustancial de trabajo de las fases anteriores y los pasos 7–37 documentados. No está demostrado que cada diferencia entre ZIPs sea correcta ni que el producto esté compilado, validado en dispositivos o publicado íntegramente. Esta auditoría evita confundir documentación/código presente con funcionalidad operativa certificada.
