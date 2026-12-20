# Paquete candidato de fuentes para publicación — 20/12/2026

Se generó un ZIP candidato a partir del paquete integrado auditado.

- Archivo: `SOSPY_FUENTES_CANDIDATAS_PUBLICACION_SEGURA_2026-12-20.zip`
- Tamaño: 9.1 MB aproximadamente.
- SHA-256: `22a5ea6c582e10a057a86daabbd7e8d755cfdfaa980a472cd6c267274eb26e42`
- Integridad: verificación `unzip -t` correcta.
- Entradas: 569 (el original tenía 570).

## Exclusiones aplicadas

Se excluyó `mobile/panic_button_flutter-master/firebase.json` por contener identificadores de un proyecto Firebase existente cuya titularidad/autorización debe confirmarse. También se aplicaron exclusiones para archivos de entorno, claves, certificados, keystores, configuración Firebase de app, bases de datos locales, dependencias descargadas, artefactos de compilación y logs.

## Importante

Este archivo es un **candidato preparado**, no una certificación de ausencia total de secretos ni una publicación en GitHub. La inspección realizada fue de nombres y patrones de alta confianza; falta un escaneo dedicado con Gitleaks/Trufflehog y revisión final de titularidad/licencias de recursos. No se ha transferido el ZIP al repositorio porque la conexión GitHub disponible en esta sesión permite crear archivos de texto y objetos Git de texto, pero no ofrece una operación de carga binaria directa desde el contenedor.

La rama de trabajo continúa siendo `integration/source-import-2026-12-19`; `main` no se modificó y no hubo despliegue.
