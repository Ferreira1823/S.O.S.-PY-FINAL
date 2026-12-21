# BLOQUEOS — S.O.S.PY

## B-2026-12-21-01 — Fuente de pantalla de perfil ciudadano no disponible

- **Estado:** RESUELTO COMO DISPONIBILIDAD DE FUENTE; implementación recuperada y publicada en la rama de integración.
- **Fuente verificada:** `panic_button_flutter-master.zip`, 1.508.489 bytes; SHA-256 `321bef363328dd346e78c6b03fd933692ea2f98108f7311918a92c9b45c96f76`.
- **Integridad:** `unzip -t` PASS; 282 entradas.
- **Archivo original:** `panic_button_flutter-master/lib/screens/profile_screen.dart`; 16.893 bytes en el ZIP.
- **Implementación publicada:** `mobile/panic_button_flutter-master/lib/screens/profile_screen.dart`, adaptada a las APIs actuales de la rama.
- **Pruebas agregadas:** `mobile/panic_button_flutter-master/test/screens/profile_screen_test.dart` (valores iniciales no inventados y persistencia local sin compartir datos médicos por defecto).
- **Salvaguardas de la adaptación:** elimina datos personales ficticios; consentimiento médico desactivado por defecto; conserva UID/contactos y demás campos existentes; no sincroniza una ruta de imagen local a Firestore; biometría solo habilita el mecanismo de sesión existente y no almacena CI/contraseña.
- **Validación pendiente:** Flutter/Dart SDK no está instalado en el entorno. Los tests se agregaron pero NO se declaran ejecutados ni aprobados. La compilación/análisis deben correr en un runner Flutter funcional.
- **Impacto restante:** la pantalla ya no bloquea por ausencia de fuente; el cierre técnico requiere ejecutar pruebas y revisar integración visual/Firestore en staging.

## B-2026-12-21-02 — Validación Flutter/Dart no ejecutable en el entorno

- **Estado:** ABIERTO.
- **Comprobación:** `flutter` y `dart` no están disponibles localmente.
- **Acción requerida:** ejecutar `flutter test`, `flutter analyze` y builds Android/iOS en un runner con el SDK y configuración de plataforma válida.
- **Regla:** no marcar PASS ni declarar la app compilable hasta obtener resultados reales.
