# Diagnóstico técnico y correcciones reproducibles — 22/12/2026

## Alcance
Trabajo realizado sobre una copia del paquete de fuentes recuperado; el ZIP de origen no fue modificado.

## Verificaciones
- Sintaxis Node del backend: PASS.
- 19 pruebas Node del verificador: PASS.
- 10 pruebas Python/SQLite: PASS.
- XML del manifiesto y estilos Android policiales: parseo correcto.

## Bloqueos detectados
1. `npm ci --no-audit --no-fund` no pudo descargar dependencias de `registry.npmjs.org` por error DNS `EAI_AGAIN`; por ello no se pudo ejecutar `npm run build`.
2. Flutter/Dart SDK no están disponibles; no se pudieron ejecutar `flutter pub get`, `flutter analyze`, `flutter test` ni builds.
3. La app ciudadana importa `firebase_options.dart`, pero el archivo no está en el paquete. Tampoco hay `google-services.json` ni `GoogleService-Info.plist`.
4. La app policial carecía del proyecto Android nativo y de scaffold iOS.
5. No se proporcionaron identificadores institucionales definitivos, Firebase institucional ni credenciales de firma.

## Correcciones
- Se agregó scaffold Android inicial para la app policial: Gradle Kotlin DSL, MainActivity, manifiesto, permisos y servicio foreground.
- `com.sospy.police` es provisional y debe sustituirse por el identificador aprobado.
- Se agregaron reglas de exclusión para configuraciones locales y material de firma.
- Se validó el XML del manifiesto y estilos.

## Pendiente
- Generar Gradle Wrapper completo con Flutter/Gradle oficial.
- Instalar Flutter/Dart y Android SDK; ejecutar pub get, analyze, test y build APK.
- Configurar Firebase de desarrollo institucional y probar Authentication/FCM.
- Recuperar/generar opciones Firebase de la app ciudadana.
- Configurar y probar iOS en macOS/Xcode.
- Reintentar npm ci y npm run build en entorno con acceso al registro.
- Ejecutar E2E en backend HTTPS de staging y dispositivos físicos.

Este scaffold no es un APK ni autoriza operación real. El backend está validado parcialmente; panel y apps móviles aún no están compilados.
