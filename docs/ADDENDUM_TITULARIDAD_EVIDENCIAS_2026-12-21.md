# Addendum — reconciliación de titularidad de evidencias

**Fecha:** 21/12/2026  
**Rama:** `fix/evidence-owner-retry-2026-12-21`

## Diferencia entre ZIP V4 y GitHub

La auditoría del ZIP V4 identificó que su copia de `evidence_capture_service.dart` vuelve a leer el UID actual al detener la captura. Al contrastar la misma ruta en `integration/backend-monitoring-e2e-2026-12-21`, se verificó que GitHub ya contiene una corrección posterior:

- Captura `_captureOwnerUid` al iniciar.
- Persiste ese UID en `activeEvidence`.
- Usa el UID capturado al guardar el registro final.
- Incluye `evidence_owner_policy.dart` y pruebas unitarias para bloquear cargas de otra cuenta o registros sin titular.

Por tanto, el defecto observado corresponde al ZIP V4 recuperado y no debe usarse para sobrescribir la versión más reciente de GitHub. La reconciliación debe conservar la corrección remota.

## Brechas adicionales corregidas en esta rama

1. La selección de evidencias pendientes ahora filtra por UID del usuario autenticado; una cuenta distinta no consume el turno de una evidencia ajena.
2. Un intento bloqueado por cambio de cuenta conserva el estado/consentimiento pendiente y registra el motivo en campos de diagnóstico, de modo que el titular pueda reintentar cuando vuelva a iniciar sesión.
3. Se vuelve a validar la identidad después de renovar el Firebase ID token y antes de iniciar la transferencia.
4. Se amplían las pruebas de política para cubrir selección de pendientes, reintento consentido fallido, otra cuenta y registros rechazados/subidos.

## Validación pendiente

No se dispone de Flutter/Dart SDK en el entorno actual. Los cambios están publicados en una rama aislada, pero las pruebas Flutter añadidas/modificadas no se declaran PASS hasta ejecutar `flutter test` y `flutter analyze` con la toolchain del proyecto. No se ha hecho merge ni despliegue.

## Límites que permanecen

- La captura ciudadana se detiene al pasar la app a segundo plano.
- No se ha demostrado cifrado de archivos multimedia locales.
- El hash SHA-256 se calcula en el servidor durante la recepción; no se ha verificado hash local antes de transferir.
- La captura y carga deben seguir separadas: SOS no depende de que el usuario grabe o suba evidencia.
- CCTV, 911 y fuentes policiales externas no se consideran integradas.
