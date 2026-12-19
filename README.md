# S.O.S.PY FINAL

Repositorio maestro del proyecto S.O.S.PY FINAL.

## Componentes de la base integrada

- `dashboard/emergency-dashboard-master/`: panel de monitoreo y backend.
- `mobile/panic_button_flutter-master/`: aplicación ciudadana Flutter.
- `mobile/police_response_app/`: aplicación móvil policial Flutter.
- `docs/`: arquitectura, seguridad, auditorías, contratos y estado de fases.

## Estado de validación

Esta base contiene trabajo de integración y pruebas automatizadas del backend. No debe considerarse un sistema listo para emergencias reales: aún requiere builds Flutter/Android, pruebas end-to-end con servicios institucionales, dispositivos físicos, Firebase configurado y validación de seguridad operacional.

## Seguridad

No incorporar secretos, claves privadas, archivos `.env`, keystores ni credenciales de servicio. Los archivos `google-services.json` deben ser específicos para cada aplicación Android y ambiente institucional.
