# S.O.S PY FINAL — JORGE FERREIRA
## Fase 3: estructura Android de la app policial

**Titularidad e identidad visible del proyecto:** S.O.S PY FINAL — Jorge Ferreira.
**Fecha:** 19-12-2026  
**Estado:** scaffold Android incorporado y revisión estática básica; compilación aún no ejecutada.

## Identidad de la aplicación

- Nombre visible previsto: **S.O.S PY FINAL — Policía**.
- Identificador técnico provisional: `com.sospy.police_response` (se conserva hasta validar Firebase, Gradle y dependencias).
- La marca visible no debe confundirse con el package ID interno, que no se renombra sin una migración técnica controlada.

## Trabajo realizado

- Se creó `mobile/police_response_app/android/` como proyecto Android independiente.
- Se añadieron archivos Gradle de configuración de proyecto y aplicación.
- Se creó `MainActivity.kt` para Flutter embedding v2.
- Se incorporaron permisos de red, notificaciones, ubicación precisa/aproximada, ubicación en segundo plano y servicio foreground de ubicación.
- Se integró la declaración del servicio `flutter_background_service` y el canal de notificaciones Firebase.
- Se añadió el recurso drawable requerido por el servicio.
- Google Services se activa sólo si existe el `google-services.json` propio de esta app. No se copió el archivo de la app ciudadana.
- Se añadieron exclusiones para configuraciones locales y credenciales al `.gitignore`.

## Comprobaciones

- El ZIP de Fase 2 de entrada pasó `unzip -t` sin errores.
- Los manifiestos XML nuevos fueron parseados correctamente.
- El paquete de Fase 3 generado pasó `unzip -t` sin errores.
- No hay Flutter, Dart ni Gradle instalados en el entorno; por ello no se ejecutó `flutter pub get`, `flutter analyze`, pruebas Flutter ni compilación APK.

## Pendientes obligatorios

1. Confirmar el package ID institucional definitivo.
2. Registrar ese ID en Firebase y añadir el `google-services.json` de la app policial.
3. Instalar toolchain Flutter/Dart/Android SDK y resolver dependencias.
4. Ejecutar análisis, pruebas y build debug.
5. Probar FCM, permisos y tracking en dispositivos institucionales autorizados.
6. Validar funcionamiento del servicio foreground y ubicación bajo restricciones de Android y fabricantes.

**Conclusión:** la aplicación policial ya tiene una estructura Android de proyecto, pero todavía no existe un APK validado. Esta fase no autoriza despliegue operativo.