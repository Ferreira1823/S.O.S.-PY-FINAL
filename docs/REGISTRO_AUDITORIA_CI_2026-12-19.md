# Registro técnico — reanudación de auditoría y CI

**Fecha:** 19 de diciembre de 2026  
**Repositorio objetivo:** `Ferreira1823/S.O.S.-PY-FINAL`  
**Base examinada:** `SOS.PY_FINAL_PAQUETE_INTEGRADO_FASES_1_A_6_2026-12-19.zip`

## 1. Verificación reproducida

Se ejecutó `bash scripts/verify-sospy.sh` desde la copia de trabajo integrada.

- **21 pruebas Node: PASS.**
- **10 pruebas SQLite: PASS.**
- Sintaxis del backend: PASS.
- Build TypeScript: no ejecutado; las dependencias del panel no quedaron instaladas en el tiempo disponible.
- Análisis/build Flutter: no ejecutado; Flutter y Dart no están instalados en el entorno de auditoría.

Se intentó `npm ci --no-audit --no-fund` en el dashboard; el proceso excedió el límite de ejecución disponible. No se interpreta como fallo de la aplicación ni como build exitoso.

## 2. Hallazgos que bloquean builds reproducibles

### Panel y backend

- `dashboard/emergency-dashboard-master/package.json` requiere Node `>=18.17`; el entorno de inspección dispone de Node 22.
- Los scripts de producción incluyen `npm run build`; existen pruebas de autorización, autenticación móvil y calidad de ubicación.
- Falta completar `npm ci` y ejecutar el build real en CI.

### App ciudadana

- `pubspec.yaml` declara Dart `^3.11.1`; el runner CI debe utilizar Flutter stable compatible.
- Android mantiene el identificador provisional `com.example.panic_button_flutter`. No cambiarlo hasta acordar el identificador definitivo y registrar la app correspondiente en Firebase.
- El paquete recibido contiene configuración Firebase asociada a ese identificador. No se asume que sea un proyecto institucional de staging ni se sube al repositorio.
- El wrapper Gradle tiene propiedades para Gradle 8.14, pero deben verificarse los scripts wrapper y el build Android en CI.
- El build APK queda condicionado a secretos de GitHub de un ambiente de pruebas: `SOSPY_CITIZEN_GOOGLE_SERVICES_JSON_BASE64` y `SOSPY_CITIZEN_FIREBASE_OPTIONS_DART_BASE64`.

### App policial

- `mobile/police_response_app` contiene Dart y fragmentos de configuración Android, pero no un proyecto Android completo ni wrapper Gradle.
- No tiene todavía package ID Android institucional confirmado ni configuración Firebase propia.
- Por tanto, puede someterse a `flutter pub get`, análisis estático y pruebas Dart; no debe declararse APK compilable hasta completar la estructura Android y la configuración institucional separada.

## 3. Medidas de protección del repositorio

Se incorpora un `.gitignore` para excluir configuración Firebase por ambiente, archivos `.env`, credenciales de servicio, claves privadas, keystores, bases locales, dependencias y artefactos de build. Los archivos Firebase se inyectan en CI solo desde secretos configurados por el titular; nunca se escriben en el historial Git.

Antes de incorporar todo el árbol fuente debe realizarse un escaneo de secretos y datos personales, revisar licencias/dependencias, y confirmar que no se incluyen bases reales, tokens, certificados ni datos de ciudadanos.

## 4. Automatización incorporada

Se añade `.github/workflows/sospy-ci.yml` para:

1. Instalar dependencias bloqueadas y ejecutar build de producción del dashboard.
2. Ejecutar análisis estático y pruebas de las dos bases Flutter.
3. Construir y publicar un APK debug ciudadano únicamente cuando el titular configure los secretos Firebase de pruebas indicados.
4. No intentar compilar APK policial mientras falte su proyecto Android nativo.

La ejecución real del workflow en GitHub es la siguiente comprobación pendiente después de integrar el código fuente auditado.

## 5. Estado y decisión

**Estado: verificación parcial favorable; no apto aún para piloto operativo.**

Los resultados Node/SQLite son positivos, pero no sustituyen builds reproducibles, pruebas Firebase, pruebas en teléfonos físicos, pruebas E2E, controles de seguridad y autorización institucional escrita. No se deben conectar 911 oficial, CCTV ni bases policiales sin autorización, integración validada y pruebas específicas.

**Siguiente trabajo técnico:** terminar CI, resolver dependencias y build del panel, completar build Android ciudadano con Firebase de staging, crear el proyecto Android de la app policial y repetir la auditoría de secretos antes de subir el código fuente.
