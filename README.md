# S.O.S PY FINAL — JORGE FERREIRA

Repositorio maestro del proyecto **S.O.S PY FINAL**, iniciativa y titularidad del proyecto de Jorge Ferreira.

## Identidad de marca

- Nombre visible oficial: **S.O.S PY FINAL — JORGE FERREIRA**.
- Dashboard: **S.O.S PY FINAL — Panel de Control**.
- Aplicación ciudadana Flutter: **S.O.S PY FINAL**.
- Aplicación policial Flutter: **S.O.S PY FINAL — Policía**.

La identidad visible debe mantenerse uniforme en títulos, encabezados, pantallas de inicio, documentación y metadatos de presentación. Los identificadores técnicos (package IDs Android, nombres de módulos, rutas, clases, APIs y claves de configuración) se conservan hasta verificar dependencias para evitar romper builds o integraciones.

## Estructura prevista de la base integrada

- `dashboard/`: panel de monitoreo y backend.
- `mobile/panic_button_flutter/`: aplicación ciudadana Flutter.
- `mobile/police_response_app/`: aplicación móvil policial Flutter.
- `docs/`: arquitectura, seguridad, auditorías, contratos y estado de fases.

## Informes publicados

- `docs/FASE3_ESTRUCTURA_ANDROID_APP_POLICIAL.md`
- `docs/FASE4A_VERIFICACION_BASE_INTEGRADA_2026-12-19.md`
- `docs/FASE4B_IDENTIDAD_OFICIAL_SOS_PY_FINAL_JORGE_FERREIRA_2026-12-19.md`
- `docs/FASE5C_AVANCE_COMPONENTE_APP_POLICIAL.md`
- `docs/FASE5C_ADDENDUM_BACKEND_FINALIZACION_POLICIAL.md`
- `docs/FASE5D_AVANCE_COMPONENTE_EVIDENCIA_PERFIL.md`
- `docs/FASE5E_AVANCE_COMPONENTE_INTEGRACIONES_IA_SERVICIOS.md`
- `docs/FASE6_IDENTIDAD_SEGURA_CREDENCIAL_QR_IA_APOYO_OPERATIVO.md`
- `docs/PLAN_PREPARACION_PILOTO_2027-01-15.md` — calendario, alcance mínimo, criterios GO/NO-GO y riesgos para el piloto del 15 de enero de 2027.
- `docs/REGISTRO_AVANCE_PILOTO_2026-12-19.md` — recuperación del paquete integrado, verificación reproducida y bloqueos de compilación.
- `docs/REGISTRO_REANUDACION_TECNICA_2026-12-19.md` — nueva comprobación de integridad, pruebas Node/SQLite y bloqueos de build.\n- `docs/REGISTRO_AUDITORIA_CI_2026-12-19.md` — hallazgos de la auditoría reanudada, configuración de CI y bloqueos concretos de compilación.
- `docs/AUDITORIA_ESTRUCTURA_Y_PREPARACION_INTEGRACION_2026-12-19.md` — revisión de manifiestos, configuración Firebase, estructura Android y criterios de publicación segura.\n- `.github/workflows/sospy-ci.yml` — automatización de pruebas y build del panel; validación Flutter y APK ciudadano condicionada a Firebase de staging.

La Fase 6 especifica el registro mediante cédula, OCR con confirmación del ciudadano, prueba de vida, consentimiento personalizado por voz, sesión persistente revocable, credencial digital con QR temporal y capacidades de IA operativa sujetas a fuentes oficiales, permisos y revisión humana. Es una especificación; no se presenta como funcionalidad ya implementada.

**Estado del repositorio en esta rama de auditoría:** contiene documentación y una importación parcial de código: 25 archivos en `dashboard/` y 19 en `mobile/` en la rama de integración de origen. No representa todavía el árbol completo del ZIP maestro (481 archivos extraídos). La rama `integration/unification-audit-2026-12-20` registra la auditoría y el proceso de unificación; no se ha sobrescrito `main` ni la rama de integración original. No se publicarán secretos, credenciales Firebase, archivos `.env`, keystores ni datos personales.

## Continuidad y Plan Maestro

- `docs/INVENTARIO_RECUPERACION_GITHUB_2026-12-20.md` — inventario de las ramas, historial y diferencias de fuentes.
- `docs/PLAN_MAESTRO_UNIFICACION_Y_PILOTO_2027-01-15_v0.1.md` — borrador del Plan Maestro con siete bloques y puertas GO/NO-GO para el piloto controlado del 15/01/2027.
- `docs/MATRIZ_TRAZABILIDAD_PLAN_MAESTRO_v0.1.md` — requisitos vinculados con fuentes, pruebas y estado de validación.

## Estado de validación

La copia de trabajo recuperada pasó **19 archivos de pruebas Node y 10 scripts SQLite** en la última ejecución reproducida el 20/12/2026. Los builds TypeScript y Flutter no se ejecutaron en ese entorno: faltaban dependencias npm y Flutter/Dart SDK. Tampoco se han completado pruebas end-to-end con Firebase institucional, dispositivos físicos, la central oficial 911 ni CCTV.

**No considerar este repositorio ni los paquetes de trabajo como sistema certificado o listo para atender emergencias reales.**

## Seguridad

No incorporar secretos, claves privadas, archivos `.env`, keystores ni credenciales de servicio. Los archivos `google-services.json` deben ser específicos para cada aplicación Android y ambiente institucional.

## Registro de avances
- [Registro de avance y resultados CI — 20/12/2026](docs/REGISTRO_AVANCE_2026-12-20.md)
- [Recuperación de fuentes y validación local — 20/12/2026](docs/RECUPERACION_FUENTES_Y_VALIDACION_LOCAL_2026-12-20.md)


- `docs/AUDITORIA_BACKEND_DASHBOARD_ZIP_2026-12-20.md` — revisión de seguridad y pruebas del bloque backend/dashboard recuperado del ZIP; documenta controles validados y tareas previas a su importación.
