# Revalidación local de la fuente integrada — S.O.S.PY FINAL

**Fecha:** 19/12/2026  
**Paquete:** `SOS.PY_FINAL_PAQUETE_INTEGRADO_REVISION_SEGURA_2026-12-19_2.zip`  
**SHA-256:** `f464381eecbcdcc32144717848b494b31b56b69bdb4c0dc820370741bd528b5a`  
**Rama de documentación:** `integration/source-import-2026-12-19`

## 1. Integridad del paquete

- ZIP de 9.030.903 bytes.
- `unzip -t`: PASS, sin errores en los datos comprimidos.
- Extracción limpia en una copia de trabajo.
- Los archivos originales de Library no fueron modificados.

## 2. Reejecución del verificador

Comando ejecutado desde la raíz del proyecto:

```bash
bash scripts/verify-sospy.sh
```

Resultados de esta ejecución:

- Sintaxis Node.js del backend: PASS.
- Pruebas Node.js: **19/19 PASS**.
- Pruebas SQLite: **10/10 PASS**.
- Build TypeScript/React: SKIP; dependencias del dashboard no instaladas.
- Flutter analyze/build: SKIP; Flutter SDK no instalado.

Esta ejecución confirma los resultados del script en este paquete. Corrige el conteo de una nota de auditoría anterior que mencionaba 21 pruebas Node: el script ejecutado en esta revalidación informa 19 pruebas Node.

## 3. Atajo físico SOS Volumen + y Volumen −

Inspección estática de:

- `mobile/panic_button_flutter-master/android/app/src/main/kotlin/com/example/panic_button_flutter/EmergencyAccessibilityService.kt`
- `mobile/panic_button_flutter-master/android/app/src/main/kotlin/com/example/panic_button_flutter/MainActivity.kt`

El código de la fuente integrada ya contiene la detección de solapamiento de ambas teclas dentro de una ventana de 600 ms, ignora repeticiones de tecla mantenida, evita re-disparos hasta que ambas teclas se suelten y emite el broadcast interno con la etiqueta `volume_up_down_chord`. La actividad principal ya no registra el receptor dinámico duplicado; la ruta queda delegada al receptor estático interno.

**Límite:** esta inspección es estática. No demuestra que Android entregue los eventos en todos los fabricantes/estados de pantalla ni que la cadena de servicio en segundo plano funcione en un teléfono real. Requiere compilación y pruebas físicas con pantalla bloqueada, app en segundo plano/proceso detenido y ahorro de batería.

## 4. Barrido preliminar de archivos sensibles

No se encontraron, mediante búsqueda por nombres, archivos con estos patrones: `.env*`, service-account JSON, keystores, `google-services.json` ni `GoogleService-Info.plist`.

Esto es un barrido preliminar por nombres, no un escaneo completo de secretos dentro del contenido ni una auditoría de seguridad. Antes de publicar fuentes se debe revisar el contenido completo y excluir credenciales, datos personales, bases locales, certificados y artefactos de ambiente.

## 5. Plataformas y bloqueos

- La app ciudadana incluye proyectos nativos Android e iOS; no se ejecutó build Flutter ni prueba física.
- La app policial conserva código Dart y fragmentos de configuración, pero no un scaffold nativo Android/iOS completo en el paquete revisado.
- No se generaron APK/IPA.
- No se ejecutaron Firebase/FCM/OpenAI reales, pruebas E2E, integración oficial 911/CCTV ni validación con operadores.

## 6. Estado y siguiente trabajo

**Estado: verificación local parcial favorable; no apto todavía para piloto operativo con incidentes reales.**

Siguientes tareas técnicas:

1. Instalar Flutter/Dart y SDK Android compatibles; ejecutar `flutter pub get`, `flutter analyze`, pruebas y build de la app ciudadana.
2. Completar scaffold Android/iOS de la app policial sin sobrescribir la lógica Dart existente.
3. Instalar dependencias del dashboard desde el lockfile y ejecutar build y pruebas HTTP/E2E.
4. Configurar Firebase/FCM de staging mediante secretos seguros fuera del repositorio.
5. Ejecutar pruebas integrales con dispositivos físicos y simulación de conectividad intermitente.
6. Revisar todos los archivos y diferencias antes de publicar el árbol de fuentes en GitHub.

Los PASS de backend/SQLite no sustituyen builds móviles, pruebas físicas, pruebas institucionales ni certificación de producción.
