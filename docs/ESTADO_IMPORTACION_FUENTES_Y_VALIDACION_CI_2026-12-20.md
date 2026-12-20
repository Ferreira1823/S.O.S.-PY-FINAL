# S.O.S.PY FINAL — importación de fuentes y CI

Fecha: 20/12/2026  
Rama: `integration/source-import-2026-12-19`

## Fuente de trabajo recuperada

Se recuperó desde la biblioteca de trabajo el paquete candidato seguro:

- `SOSPY_FUENTES_CANDIDATAS_PUBLICACION_SEGURA_2026-12-20.zip`
- Tamaño: 9.030.254 bytes.
- El archivo se pudo materializar y extraer en el entorno de trabajo.
- Contiene 477 archivos.
- Incluye panel/backend, app ciudadana, código Dart policial, documentación y scripts.

La recuperación del ZIP no equivale a importar sus 477 archivos a GitHub. La publicación completa del árbol fuente sigue pendiente; no se debe presentar este repositorio como completo hasta verificarla.

## Cambios realizados en esta rama

- Se añadió documentación de estado y requisitos de la app policial en `mobile/police_response_app/README.md`.
- Se amplió `.github/workflows/verify.yml` para incorporar validación Flutter con `flutter pub get`, `flutter analyze` y `flutter test` para ambas aplicaciones cuando sus `pubspec.yaml` estén presentes.
- Los pasos Flutter están protegidos con `hashFiles` para que no fallen por ausencia temporal de las fuentes móviles en la rama.
- No se modificó `main`, no se fusionó y no se desplegó producción.

## Validación que falta ejecutar en CI

Una vez importadas las fuentes móviles:
1. Revisar el resultado real de Flutter CI.
2. Resolver errores de análisis y pruebas.
3. Generar plataformas nativas completas para la app policial.
4. Ejecutar build Android en CI y build iOS en macOS.
5. Probar notificaciones, GPS, cola offline y ciclo completo en dispositivos.

## Bloqueos técnicos que no se deben ocultar

- No hay compilación Flutter local demostrada en este entorno.
- No se deben inventar credenciales Firebase institucionales.
- El scaffold nativo policial debe generarse y probarse con SDK real.
- iOS necesita validación específica; declarar modos de background no garantiza rastreo continuo.
- El circuito ciudadano → 911 → unidad policial aún requiere prueba E2E con dispositivos y servicios autorizados.

## Seguridad

El paquete candidato fue preparado con exclusiones de archivos sensibles de alta confianza, pero no se ha ejecutado un escaneo dedicado completo con Gitleaks/Trufflehog. No afirmar ausencia absoluta de secretos sin ese escaneo.
