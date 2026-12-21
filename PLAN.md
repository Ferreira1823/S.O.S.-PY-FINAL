# PLAN DE CONTINUIDAD — S.O.S.PY

**Corte:** 21/12/2026  
**Repositorio:** `Ferreira1823/S.O.S.-PY-FINAL`  
**Rama activa de integración:** `integration/backend-monitoring-e2e-2026-12-21`  
**PR de integración:** #2 (borrador; no fusionar sin autorización).  
**PR de corrección de titularidad de evidencias:** #5 (borrador separado; basada en un commit anterior de la rama #2).

## Estado confirmado

- Se mantiene `main` intacta. No se fusionó ni desplegó.
- El bloque de servicios móviles, outbox SOS por UID/servidor, autenticación, widgets visuales y pantalla Splash ya está publicado en la rama de integración.
- La PR #5 contiene una corrección adicional de reintentos de evidencias ligada al UID; sigue separada y pendiente de conciliación.
- La fuente `panic_button_flutter-master.zip` fue recuperada de la Biblioteca, verificada con `unzip -t` (282 entradas) y SHA-256 `321bef363328dd346e78c6b03fd933692ea2f98108f7311918a92c9b45c96f76`.

## Iteración completada: pantalla de perfil ciudadano

- Restaurado `mobile/panic_button_flutter-master/lib/screens/profile_screen.dart` en la rama de integración, adaptándolo a los servicios actuales.
- Agregados tests widget para comprobar que no se inventan datos personales/médicos y que el perfil se guarda localmente sin compartir notas médicas por defecto.
- La implementación conserva campos existentes del perfil (incluidos UID y contactos), evita enviar a Firestore la ruta local de la foto y no persiste CI ni contraseña para biometría.
- Commit de implementación: `81f28c73df650ded63fd227c8bee31e824e25dfa`.
- Commit de pruebas: `3135a0dfb1d460103628888637050a595c115ae4`.
- Estado de validación: **PENDIENTE**. No hay Flutter/Dart SDK en este entorno; los tests añadidos no se declaran ejecutados.

## Próxima tarea atómica

Restaurar y adaptar `mobile/panic_button_flutter-master/lib/screens/panic_home_screen.dart` desde el ZIP original. Es una dependencia central de `main.dart`, Splash y del flujo posterior al login/perfil. Antes de publicarla, comparar imports, controladores y servicios con la rama actual y agregar una prueba mínima de navegación/estado.

## Puertas y bloqueos vigentes

1. Ejecutar `flutter test` y `flutter analyze` en runner Flutter; luego builds Android/iOS.
2. Restaurar las pantallas ciudadanas que aún faltan (inicio SOS y onboarding) sin sobrescribir servicios de seguridad ya corregidos.
3. Completar configuración Firebase por plataforma con valores reales suministrados de forma segura; no inventar archivos ni credenciales.
4. Conciliar PR #5 con la cabeza actual de PR #2 antes de integrar su corrección de evidencias.
5. Mantener pendientes las pruebas React/TypeScript, integración Node/SQLite real, staging Firebase y E2E ciudadano → backend → monitoreo → app policial → cierre.
6. No declarar integración institucional, conexión a 911/CCTV ni autorización de piloto hasta contar con acuerdos y pruebas verificables.

## Reglas de ejecución

- Una tarea atómica por iteración: código + prueba/validación mínima + actualización de este plan y `BLOQUEOS.md`.
- Publicar cada bloque en esta rama; conservar PRs en borrador y `main` sin cambios.
- No reemplazar carpetas completas con ZIP ni reintroducir versiones antiguas de servicios.
- No marcar tests/builds como PASS si no se ejecutaron.
