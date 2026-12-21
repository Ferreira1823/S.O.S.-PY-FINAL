# Aislamiento de titularidad de evidencias móviles — 20/12/2026

## Hallazgo

La captura local guardaba un UID al iniciar, pero al detenerla reconstruía el registro leyendo el usuario Firebase vigente. Si la sesión cambiaba durante una grabación, el archivo podía quedar atribuido localmente a otra cuenta. Además, el flujo de carga utilizaba la sesión vigente sin comparar su UID con el titular guardado en la evidencia.

## Correcciones aplicadas en esta rama

1. La captura conserva `_captureOwnerUid` desde el inicio hasta el guardado del archivo. El UID del registro ya no se toma de la sesión al detener la grabación.
2. La carga exige que el UID propietario guardado exista y coincida exactamente con el UID Firebase activo.
3. La propiedad se vuelve a validar después del diálogo de consentimiento, porque la cuenta podría cambiar mientras está abierto.
4. Evidencias heredadas sin UID verificable y evidencias de otra cuenta quedan bloqueadas para envío desde este flujo; el archivo local no se elimina.
5. Se agregó una política pura y pruebas unitarias para coincidencia, cuenta distinta, UID ausente y sesión ausente.

## Archivos

- `mobile/panic_button_flutter-master/lib/services/evidence_capture_service.dart`
- `mobile/panic_button_flutter-master/lib/services/evidence_upload_service.dart`
- `mobile/panic_button_flutter-master/lib/services/evidence_owner_policy.dart`
- `mobile/panic_button_flutter-master/test/services/evidence_owner_policy_test.dart`

## Estado de validación

- Cambios y referencias de archivos comprobados en la rama GitHub.
- Las pruebas Dart/Flutter todavía no se han ejecutado en este entorno. El runner de GitHub Actions continúa fallando antes de exponer pasos o logs.
- Esta corrección cliente es una defensa adicional, no sustituye la autorización del servidor.

## Bloqueo de servidor que debe verificarse antes de piloto

El endpoint de carga debe validar del lado servidor, usando el UID derivado del Firebase ID token (nunca un UID enviado por el cliente), que ese usuario es propietario o está autorizado para acceder a la emergencia indicada. También debe comprobar estado/permiso del incidente, consentimiento, límites de tamaño y tipo MIME, y guardar la evidencia bajo una ruta no controlada por el cliente. No se pudo confirmar esa autorización servidor desde los archivos backend visibles en esta rama, por lo que no se declara cerrada la seguridad integral de evidencias.

## Criterio de cierre

No habilitar el piloto con evidencias hasta verificar pruebas de servidor de acceso cruzado entre dos cuentas, cambio de sesión durante captura/carga, registros heredados sin titular, rechazo de MIME/tamaño inválido, y conservación del archivo local cuando la carga falla.
