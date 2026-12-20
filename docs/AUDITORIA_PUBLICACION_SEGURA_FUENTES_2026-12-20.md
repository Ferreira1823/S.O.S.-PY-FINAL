# Auditoría previa a publicación de fuentes — 20/12/2026

## Alcance y material examinado

- Archivo: `SOS.PY_FINAL_PAQUETE_INTEGRADO_REVISION_SEGURA_2026-12-19_2.zip`
- Tamaño: 9.030.903 bytes.
- SHA-256: `f464381eecbcdcc32144717848b494b31b56b69bdb4c0dc820370741bd528b5a`
- Integridad: `unzip -t` finalizó sin errores.
- Entradas: 570.
- Directorio raíz: `SOS.PY_FINAL_INTEGRADO/`.

## Resultado de inspección

1. No se encontraron por nombre archivos `.env`, claves privadas PEM/KEY, keystores, certificados P12/PFX, archivos de cuenta de servicio Firebase, `google-services.json`, `GoogleService-Info.plist`, bases de datos locales, APK/AAB/IPA, `node_modules`, `.dart_tool` ni directorios `build`.
2. La búsqueda de patrones de alta confianza no encontró claves típicas de AWS, Google API, OpenAI, GitHub, Slack ni bloques de claves privadas.
3. Los hallazgos de palabras `password`/ `token` en código corresponden a campos de autenticación, variables de entorno y tokens de sesión/FCM; la inspección focalizada no detectó credenciales literales. Esto no equivale a una auditoría criptográfica exhaustiva ni a un escaneo con Gitleaks/Trufflehog, que no están instalados en este entorno.
4. El backend exige `SOSPY_JWT_SECRET` y `SOSPY_ADMIN_PASSWORD` desde variables de entorno; no contiene un valor predeterminado incrustado para esas credenciales.
5. `mobile/panic_button_flutter-master/firebase.json` contiene identificadores de un proyecto Firebase existente (`projectId` y app IDs). Aunque no son claves privadas por sí mismos, se recomienda excluir ese archivo de la publicación hasta confirmar titularidad y autorización de publicación del proyecto Firebase.
6. Hay dos imágenes de marca grandes en el dashboard (aprox. 5,89 MB y 1,19 MB). No son credenciales; deben conservarse si se autoriza la publicación de los recursos visuales.

## Estado de los proyectos móviles

- App ciudadana `mobile/panic_button_flutter-master`: contiene estructuras nativas Android e iOS.
- App policial `mobile/police_response_app`: contiene código Dart, `pubspec.yaml` y fragmentos/recursos Android, pero no contiene directorios nativos completos `android/` ni `ios/`. El bootstrap requiere Flutter SDK y validación posterior.
- Los dos `pubspec.yaml` declaran Dart SDK `^3.11.1`; la compilación debe ejecutarse con una versión compatible.

## Decisión de publicación segura

**No se autoriza todavía una publicación masiva/ciega del ZIP completo.** Antes de importar fuentes:
- excluir archivos de configuración de entorno, credenciales, bases de datos, certificados, keystores, artefactos de compilación, dependencias descargadas y datos personales;
- excluir temporalmente `mobile/panic_button_flutter-master/firebase.json` hasta confirmar la titularidad del proyecto Firebase;
- preservar el código fuente y los recursos de marca que sean propiedad/autorizados;
- ejecutar un escáner dedicado de secretos y revisar manualmente cualquier coincidencia;
- validar el manifiesto final de archivos y el tamaño de cada objeto.

## Limitación operativa de esta etapa

El ZIP fue recuperado y auditado en el entorno de trabajo. En esta sesión no está disponible una vía de transferencia binaria directa desde el contenedor al repositorio GitHub; por ello, este informe registra la preparación y los bloqueos, pero **no afirma que las 570 entradas hayan sido publicadas**. No se ha modificado `main` ni se ha desplegado producción.

## Próximas acciones en orden

1. Confirmar autorización sobre el proyecto Firebase identificado en `firebase.json`, o mantenerlo excluido y regenerar configuración para el proyecto institucional.
2. Completar escaneo dedicado de secretos y preparar manifiesto de publicación.
3. Transferir fuentes seguras a la rama `integration/source-import-2026-12-19` mediante un canal de carga binaria aprobado.
4. Crear plataformas nativas Android/iOS de la app policial y validarlas con Flutter.
