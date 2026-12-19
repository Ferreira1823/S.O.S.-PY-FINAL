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

**Estado del repositorio:** actualmente contiene este README y documentos de las fases 3 y 4A. Los códigos completos del dashboard y las aplicaciones Flutter aún no están publicados en este repositorio; su incorporación se hará después de revisar configuración Firebase y secretos.

## Estado de validación

La base de trabajo ha superado pruebas automatizadas Node y SQLite descritas en `docs/FASE4A_VERIFICACION_BASE_INTEGRADA_2026-12-19.md`. No debe considerarse un sistema listo para emergencias reales: aún requiere builds Flutter/Android y dashboard, pruebas end-to-end con servicios institucionales, dispositivos físicos y validación de seguridad operacional.

## Seguridad

No incorporar secretos, claves privadas, archivos `.env`, keystores ni credenciales de servicio. Los archivos `google-services.json` deben ser específicos para cada aplicación Android y ambiente institucional.