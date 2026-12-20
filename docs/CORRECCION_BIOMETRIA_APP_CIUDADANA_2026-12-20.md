# Correccion local de acceso biometrico — 2026-12-20

## Cambio implementado en la copia de trabajo
Se modifico la app ciudadana Flutter en:
- `mobile/panic_button_flutter-master/lib/services/storage_service.dart`
- `mobile/panic_button_flutter-master/lib/services/auth_service.dart`
- `mobile/panic_button_flutter-master/lib/screens/login_screen.dart`

La biometria ya no recupera ni almacena CI/contraseña. Ahora solicita autenticacion local del sistema operativo y solo desbloquea una sesion Firebase que ya exista. Si la sesion no existe o expiro, la pantalla solicita inicio de sesion manual con contraseña.

La inicializacion elimina las claves heredadas `biometric_ci` y `biometric_pass` de SharedPreferences para limpiar instalaciones actualizadas. Desactivar biometria tambien elimina esas claves.

## Validaciones ejecutadas
- Script local `scripts/verify-sospy.sh`: sintaxis backend PASS; 19/19 pruebas Node PASS; 10/10 pruebas SQLite PASS.
- Comprobaciones estaticas de seguridad movil: sin getters de CI/contraseña biometrica, sin llamada de persistencia de credenciales, limpieza de claves heredadas y requisito de sesion Firebase existente: PASS.
- Flutter analyze/build: SKIP; Flutter SDK no instalado en el entorno.

## Limitaciones
Este cambio esta aplicado en la copia local recuperada y se incluye en el paquete de fuentes de revision. Todavia no esta incorporado al codigo de GitHub. Requiere `flutter analyze`, pruebas automatizadas Flutter y pruebas en Android/iOS reales, incluyendo sesion vigente, sesion expirada, desactivacion biometrica y migracion desde versiones antiguas.

No se afirma que el cliente Flutter este validado ni listo para produccion.
