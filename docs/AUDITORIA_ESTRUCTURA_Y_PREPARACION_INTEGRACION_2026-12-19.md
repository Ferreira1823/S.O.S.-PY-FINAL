# Auditoría de estructura y preparación de integración — 19/12/2026

## Alcance de esta revisión

Se inspeccionó la copia de trabajo del paquete integrado de Fases 1 a 6, sin publicar todavía su árbol de código en GitHub. Se revisaron manifiestos de dependencias, estructura Android y archivos de configuración sensibles.

## Hallazgos comprobados

### Dashboard

- Node disponible en el entorno: v22.16.0; npm: 10.9.2.
- `package.json` declara Node `>=18.17`.
- Existe `package-lock.json` con lockfileVersion 3.
- Scripts disponibles: `build`, `test`, `server`, `test:authz`, `test:mobile-auth`, `test:location-quality`.
- `npm ci --no-audit --no-fund` fue intentado en esta sesión y agotó el límite de ejecución de 120 segundos. No hay resultado de instalación completa ni build de producción; ambos siguen pendientes.

### App ciudadana Flutter

- El manifiesto exige Dart `^3.11.1`.
- Se encontraron dos copias de `google-services.json` y un `lib/firebase_options.dart` en el paquete recibido.
- Estos archivos no se deben publicar en Git ni reutilizar automáticamente como configuración institucional de staging. La integración debe usar credenciales de un proyecto de pruebas aprobado y secretos de GitHub.
- El identificador Android observado en la base es provisional (`com.example.panic_button_flutter`). Debe confirmarse antes de registrar el paquete definitivo en Firebase o distribuir APK.

### App policial Flutter

- El manifiesto también exige Dart `^3.11.1`.
- Hay código Dart y `pubspec.yaml`, pero no se encontró directorio Android con los archivos de proyecto requeridos.
- No existe todavía base suficiente para generar APK Android policial. Se necesita completar la estructura nativa Android, confirmar package ID institucional y registrar una app Firebase separada.
- No se debe copiar la configuración Firebase ciudadana a la app policial.

### Higiene de publicación

- Se localizaron archivos de configuración Firebase que deben mantenerse fuera del repositorio.
- El escaneo de patrones comunes de claves privadas y tokens en los archivos de texto revisados no produjo coincidencias. Esto no equivale a una auditoría exhaustiva de secretos ni reemplaza un escáner especializado sobre el historial Git.
- El árbol contiene archivos de diagnóstico, scripts auxiliares y pruebas históricas. Deben revisarse por separado para excluir bases locales, registros, datos personales, dumps y artefactos no necesarios antes de publicar.

## CI en GitHub

Se incorporó un workflow que detecta si el código fuente existe en el repositorio y, si está presente, ejecuta las etapas correspondientes. La ejecución verde actual confirma que el workflow puede ejecutarse y detectar ausencia de fuentes; no confirma builds ni análisis Flutter, porque los proyectos aún no están en el repositorio.

Workflow: `.github/workflows/sospy-ci.yml`.

## Decisión técnica

No publicar todavía el paquete completo como si estuviera auditado. Primero separar fuentes de configuraciones por ambiente, excluir archivos sensibles y de diagnóstico, validar licencias y ejecutar builds reproducibles. La app policial necesita completar Android antes de poder producir una APK.

**Estado:** revisión estructural parcial completada; incorporación de código, builds, pruebas en dispositivos y pruebas end-to-end pendientes.
