# BLOQUEOS — S.O.S.PY

## B-2026-12-21-01 — Fuente de pantalla de perfil ciudadano no disponible

- **Estado:** ABIERTO — bloquea la recuperación/integración de `profile_screen.dart`.
- **Rama revisada:** `integration/backend-monitoring-e2e-2026-12-21`.
- **Comprobaciones:** se buscó `mobile/panic_button_flutter-master/lib/screens/profile_screen.dart` en la rama de trabajo y en las ramas conocidas `integration/source-import-2026-12-19`, `integration/unification-audit-2026-12-20` y `audit/sospy-v4-reconciliation-2026-12-21`; GitHub respondió NOT_FOUND en todas.
- **Dependencia:** el login existente navega a `ProfileScreen(isMandatory: true)`; antes de restaurar hay que recuperar la implementación original y verificar su constructor, imports y contrato con `StorageService`/Firestore.
- **Acción requerida:** volver a poner disponible el ZIP V4 o el archivo original de perfil en esta sesión, o localizar una rama/commit que realmente contenga el archivo.
- **Decisión segura:** no inventar ni reconstruir una pantalla sustituta sin la fuente, para evitar perder comportamiento previo o introducir APIs inexistentes.
- **Impacto:** la tarea de perfil queda detenida. No se modificó `main`, no se hizo merge ni despliegue.
