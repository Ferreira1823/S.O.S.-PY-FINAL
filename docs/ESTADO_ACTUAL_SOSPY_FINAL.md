# S.O.S.PY FINAL — estado técnico verificado

**Corte:** 19 de diciembre de 2026. Fuente: copia integrada derivada del paquete acumulado Fases 1–6 y contrastada con los ZIP originales. Los ZIP originales permanecen intactos.

## Los cinco componentes

| Componente | Presente en la copia | Validación | Pendiente crítico |
|---|---|---|---|
| App ciudadana Flutter | Registro/perfil, SOS, GPS, cola/reintentos, autenticación Firebase, servicios de emergencia y módulos de evidencia local/carga por consentimiento | Pruebas backend/políticas y ubicación; comparación con ZIP original | Flutter analyze/build y pruebas físicas Android/iOS; configuración Firebase de ambiente debe reponerse de forma segura. Captura audio/video no validada en hardware ni continuidad en segundo plano. |
| Centro de monitoreo 911 | Dashboard, servidor, autenticación/RBAC, emergencias, cronología, evidencias, móviles, asignaciones, respaldos, auditoría y políticas IA | Sintaxis Node; 21 pruebas Node; 10 pruebas SQLite | Dependencias, build TypeScript/React, pruebas HTTP/E2E y despliegue de ensayo. No hay conexión oficial con 911 demostrada. |
| App policial Flutter | Código Dart de login institucional, asignaciones, estados, ubicación, Socket.IO, FCM/polling y cola offline | Revisión de código y pruebas backend relacionadas | Faltan scaffolds nativos Android/iOS completos; no hay APK/IPA ni validación con agentes/dispositivos reales. |
| S.O.S.PY AI | Asistente y políticas de contexto, fuentes, permisos, voz manual y revisión humana | Pruebas de políticas IA y sanitización | Proveedor OpenAI/modelo institucional no configurados ni validados; no consulta bases policiales externas. |
| Servidores/base de datos | SQLite, migraciones, autenticación, RBAC, eventos, evidencia, backups, health checks y límites | 10 pruebas SQLite aisladas/integración | Firebase Admin real, restauración de backups, carga, hardening y despliegue institucional. |

## Trabajo presente en código/documentación

- Fases 1–4: fiabilidad SOS, seguridad inicial del panel, roles/permisos y usuarios institucionales.
- Fase 5 y 5B–5D: identidad móvil, propiedad de emergencias, calidad/antigüedad de ubicación, recuperación y SOS/ubicación en segundo plano.
- Fase 6 pasos 1–6: compatibilidad/permisos, flujo SOS, expediente cronológico y conexión al monitoreo.
- Fase 6 pasos 7–28 y 30–37: móviles/asignaciones, app policial, sincronización, mapa, despacho, FCM, GPS, evidencia, asistente IA, voz, canal policial, health checks, respaldos, hardening, migraciones, recomendación de móviles, streaming, autorización y frescura de fuentes.
- No aparece README de paso 29; queda como hueco de numeración a aclarar, no como funcionalidad perdida confirmada.
- La especificación de identidad/OCR/credencial QR/consentimiento de voz existe como documento; no equivale a OCR productivo ni verificación oficial.

## Resultado de pruebas locales del 19-12-2026

- Sintaxis Node del backend: PASS.
- 21 pruebas Node: PASS.
- 10 pruebas SQLite: PASS.
- Build TypeScript/React: SKIP por dependencias no instaladas.
- Flutter analyze/build: SKIP porque Flutter/Dart no están instalados.
- Sin pruebas end-to-end con Firebase/OpenAI institucionales, dispositivos Android/iOS, operadores reales ni centro 911.

## Diferencias con ZIP originales

La matriz completa está en `MATRIZ_DIFERENCIAS_ZIP_ORIGINALES_2026-12-19.md`.

- Dashboard: 119 originales, 198 en copia; 101 idénticos, 17 modificados, 1 omitido (`emergencies.db`) y 80 añadidos.
- App ciudadana: 207 originales, 212 en copia; 185 idénticos, 22 modificados, 3 omitidos (`google-services.json` y `firebase_options.dart`, configuración Firebase de ambiente) y 5 añadidos.
- La revisión semántica completa de los 17 cambios del dashboard y 22 de la app ciudadana sigue pendiente; no se declara ausencia total de regresiones.

## Seguridad y límites

- IA como apoyo a operadores autorizados; sin decisiones autónomas de despacho, detención, identificación concluyente o cierre.
- No se permite activación remota encubierta de cámara/micrófono del ciudadano.
- Evidencias: selección previa, almacenamiento local y carga individual solo con consentimiento. Retención/cadena de custodia requiere aprobación institucional.
- 911, CCTV, Portal Paraguay, KOICA, bases policiales, Ministerio de la Mujer y MINNA no se presentan como integraciones activas sin acuerdos, permisos y pruebas.
- Zero-rating/sin saldo requiere acuerdo formal con CONATEL/operadoras; no está habilitado.
- Alcance requerido: Android e iOS para ambas apps y panel web; permisos/background se validan por separado.

## GitHub y entrega

Repositorio del titular: `Ferreira1823/S.O.S.-PY-FINAL` (privado). La rama `integration/source-import-2026-12-19` contiene documentación y scripts de preparación, no el árbol completo del dashboard y las apps. El ZIP de revisión segura se genera localmente y pasó prueba de integridad. La publicación íntegra requiere ejecutar `scripts/publish-to-github.sh` desde la copia descomprimida con Git y `GH_TOKEN` configurado en la terminal del titular; nunca compartir el token en el chat.

## Bloqueos y siguiente secuencia

1. Completar diff semántico de los 39 archivos modificados.
2. Instalar dependencias del dashboard y ejecutar build/tests.
3. Instalar Flutter/Dart y Android SDK; generar scaffolds Android/iOS policiales sin sobrescribir código.
4. Ejecutar analyze/build de ambas apps y corregir errores.
5. Probar flujo ciudadano → centro → agente → expediente/evidencia en dispositivos Android e iOS.
6. Configurar Firebase/OpenAI institucionales en entornos de prueba con secretos fuera del repositorio.
7. Probar seguridad, carga, recuperación/restauración y realizar revisión legal/institucional.
8. Publicar el árbol completo en la rama de integración y verificar rutas/commit.
9. Preparar el piloto controlado objetivo del 15 de enero de 2027 solo si se superan criterios de seguridad y operación.

**Conclusión:** hay implementación sustancial y pruebas automatizadas aprobadas, pero no hay todavía build completo, validación de dispositivos, integraciones institucionales reales ni publicación íntegra del código fuente. No es una versión certificada ni apta para emergencias reales.
