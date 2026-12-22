# Estado de scaffolding de plataforma — S.O.S.PY Policía

## Android
Se creó una estructura nativa Android inicial con Gradle Kotlin DSL, `MainActivity`, permisos de ubicación/notificaciones, servicio de ubicación en primer plano y canal FCM predeterminado. El identificador `com.sospy.police` es provisional y requiere aprobación institucional.

## Pendiente para compilar y ejecutar
- Instalar Flutter/Dart compatible con `sdk: ^3.11.1` y Android SDK.
- Generar/instalar Gradle Wrapper completo (`gradlew`, `gradlew.bat` y `gradle-wrapper.jar`) mediante `flutter create` o `gradle wrapper` en entorno Android oficial.
- Ejecutar `flutter pub get`, `flutter analyze`, `flutter test` y `flutter build apk --debug`.
- Configurar Firebase de desarrollo institucional y validar Firebase Authentication/FCM en dispositivo.
- Revisar permisos runtime y política Android de ubicación en segundo plano.
- Configurar firma release fuera del repositorio.

## iOS
No se creó scaffold iOS en este cambio. Requiere macOS/Xcode para generar, configurar y probar capacidades, APNs y firma. No declarar soporte iOS policial hasta completar esa validación.

El arranque ahora falla de forma cerrada si Firebase no está configurado: la pantalla informa el bloqueo y no permite autenticación. Este scaffolding no es un APK compilado ni autoriza despliegue operativo.
