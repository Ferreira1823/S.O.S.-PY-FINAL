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

**Estado del repositorio:** actualmente contiene documentación, no los códigos completos del dashboard ni de las aplicaciones Flutter. Los paquetes de trabajo se están preparando y revisando antes de incorporar el código fuente completo. No se publicarán secretos, credenciales Firebase, archivos `.env`, keystores ni datos personales.

## Estado de validación

La copia de trabajo integrada pasó **21 pruebas Node y 10 pruebas SQLite** en la última ejecución local. Los builds TypeScript y Flutter no se ejecutaron en este entorno: faltan dependencias npm y Flutter/Dart SDK. Tampoco se han completado pruebas end-to-end con Firebase institucional, dispositivos físicos, la central oficial 911 ni CCTV.

**No considerar este repositorio ni los paquetes de trabajo como sistema certificado o listo para atender emergencias reales.**

## Seguridad

No incorporar secretos, claves privadas, archivos `.env`, keystores ni credenciales de servicio. Los archivos `google-services.json` deben ser específicos para cada aplicación Android y ambiente institucional.