# Importación de fuente maestra a GitHub — 19/12/2026

## Repositorio objetivo
- `Ferreira1823/S.O.S.-PY-FINAL`
- Rama de trabajo: `integration/source-import-2026-12-19`
- `main` no se modifica durante la importación.

## Fuente de verdad
`SOS.PY_FINAL_PAQUETE_INTEGRADO_FASES_1_A_6_2026-12-19.zip` y la revisión saneada `SOS.PY_FINAL_PAQUETE_INTEGRADO_REVISION_SEGURA_2026-12-19.zip`.

## Estructura consolidada
- `dashboard/emergency-dashboard-master/`: panel web y backend.
- `mobile/panic_button_flutter-master/`: app ciudadana Flutter.
- `mobile/police_response_app/`: app policial Flutter.
- `docs/`: arquitectura, auditoría, fases y preparación del piloto.
- `scripts/`: verificaciones y automatización.

## Reglas
1. Excluir bases locales, secretos, llaves, keystores, `.env` y configuración Firebase específica de ambiente.
2. Mantener el código original y registrar cambios; no reemplazar módulos por prototipos.
3. Publicar el árbol en una rama de integración y revisar el diff antes de fusionar a `main`.
4. Ejecutar pruebas backend/SQLite; dashboard y Flutter deben compilar en CI con dependencias instaladas.
5. iOS requiere runner macOS y configuración Apple; no declarar IPA firmada sin certificados.

## Límite de publicación
La rama de integración ya fue creada. La conexión actual permite operaciones Git Data y archivos de texto, pero no transfiere directamente el directorio local completo. Por eso, esta documentación no significa que el código completo esté publicado.