# PLAN DE CONTINUIDAD — S.O.S.PY

**Corte:** 21/12/2026  
**Objetivo de referencia:** piloto controlado el 15/01/2027 (no equivale a declarar el sistema 100 % terminado).  
**Repositorio:** `Ferreira1823/S.O.S.-PY-FINAL`  
**Rama activa:** `integration/backend-monitoring-e2e-2026-12-21`  
**PR #2:** borrador, sin merge. **PR #5:** borrador separado, pendiente de conciliación.

## Estado confirmado

- `main` permanece intacta; no hubo merge ni despliegue.
- La rama de integración contiene avances en autenticación, almacenamiento local, outbox SOS particionada por UID/servidor, servicios de emergencia y componentes base.
- `panic_button_flutter-master.zip` está disponible en la Biblioteca; integridad ZIP PASS, 282 entradas, SHA-256 `321bef363328dd346e78c6b03fd933692ea2f98108f7311918a92c9b45c96f76`.

## Iteración completada: perfil ciudadano

- Restaurado y adaptado `mobile/panic_button_flutter-master/lib/screens/profile_screen.dart`.
- Agregados tests widget para defaults sin datos ficticios y guardado local con consentimiento médico desactivado.
- Se preservan datos preexistentes del perfil y se evita enviar rutas locales de imagen a Firestore.
- Commits publicados: `81f28c73df650ded63fd227c8bee31e824e25dfa`, `3135a0dfb1d460103628888637050a595c115ae4`.
- **Validación Flutter:** pendiente. No hay SDK local y no se reporta test/build PASS.

## Iteración completada: StatusCard

- Restaurado `mobile/panic_button_flutter-master/lib/widgets/status_card.dart` como componente autónomo.
- Adaptado a las APIs vigentes de `PermissionService`, `StorageService` y `ConnectivityService` verificadas en la rama.
- Eliminada la navegación hacia `PermissionSettingsScreen`, que todavía no existe en la rama y habría dejado un import roto.
- Añadidas comprobaciones de `mounted` antes de actualizar estado tras operaciones asíncronas.
- Commit publicado: `da0c81057c57227431fa5d1354b94342194eb9d0`.
- Validación estructural por lectura posterior del archivo: confirmado que no importa la pantalla ausente, conserva el stream de conectividad y protege actualizaciones asíncronas con `mounted`.
- **No ejecutado:** `flutter analyze` ni `flutter test`; sigue faltando el SDK.

## Iteración de inspección: PanicHomeScreen

- Revisado el archivo original `lib/screens/panic_home_screen.dart` (18.475 bytes).
- No se publicó porque la rama carece de dependencias directas y transitivas importantes: EmergencyActiveScreen, HistoryScreen, StatusCard (ahora restaurado), CommandCenterDrawer y SecurityPinModal, además de otras pantallas enlazadas.
- Copiar únicamente PanicHomeScreen provocaría imports no resueltos. Copiar todos los módulos sin conciliar servicios actuales podría revertir correcciones de seguridad y outbox.
- Resultado: se mantiene el bloqueo hasta recuperar dependencias compatibles.

## Próxima tarea atómica

Recuperar `SecurityPinModal` solo después de revisar el contrato vigente de almacenamiento/biometría y corregir el PIN predeterminado inseguro heredado (`1234`) sin romper el flujo de autenticación. Añadir validación automatizable; no publicar el modal heredado sin esa corrección.

## Hitos para el piloto controlado — 15/01/2027

1. **App ciudadana:** registro/login, perfil, contactos, permisos, activación SOS, GPS, seguimiento, refuerzo, cancelación/cierre e historial.
2. **Backend y datos:** persistencia, deduplicación, ACK/outbox, titularidad UID, auditoría, validación de evidencias y manejo de fallos de red.
3. **Centro de monitoreo:** recepción de alertas, mapa, estados, asignación, notificaciones y cierre trazable.
4. **App policial:** recepción/asignación, navegación, actualización de estado y confirmación de atención.
5. **Pruebas E2E:** ciudadano → backend → monitoreo → móvil policial → cierre; escenarios offline, permisos denegados, duplicados y reconexión.
6. **Operación piloto:** seguridad, privacidad/consentimiento, respaldo, monitoreo, responsables, protocolo de incidentes y aceptación institucional.

## Bloqueos y puertas de calidad

- Flutter/Dart SDK y runners de CI para `flutter test`, `flutter analyze`, builds Android/iOS.
- Pantallas faltantes de PanicHomeScreen; ver `BLOQUEOS.md`.
- Configuración Firebase real por plataforma; no inventar credenciales.
- Conciliar PR #5 con la cabeza actual de PR #2 antes de fusionar.
- Validar build React/TypeScript, backend Node/SQLite y staging Firebase.
- Probar el circuito E2E con datos de prueba y dispositivos reales.
- No declarar conexión institucional a 911/CCTV ni autorización de piloto sin acuerdos y pruebas.

## Reglas de ejecución

- Una tarea atómica por iteración: código + prueba/validación mínima + actualización de este plan y `BLOQUEOS.md`.
- Publicar bloques en la rama activa; mantener PRs en borrador y `main` sin cambios hasta autorización.
- No copiar carpetas completas ni reintroducir versiones antiguas de servicios.
- No declarar tests, builds, integraciones ni porcentaje completado sin evidencia reproducible.
