# Auditoría de evidencia ciudadana y autenticación móvil — 2026-12-20

## Resumen
Se revisó el flujo implementado de captura local, decisión de carga, transmisión al backend y almacenamiento privado. La base funcional está presente y las pruebas específicas del backend pasan. No se realizó una prueba con cámara/micrófono reales ni un envío desde un teléfono.

## Flujo encontrado en la app ciudadana
1. El ciudadano selecciona previamente el modo de evidencia: ninguno, audio, video o audio+video.
2. Al activar SOS, la captura se inicia usando ese modo; la captura se guarda en almacenamiento de la aplicación bajo una carpeta asociada al identificador de emergencia.
3. Al detenerse, el archivo queda registrado en el perfil local con estado `stored_locally` y `uploadConsent: ask`.
4. Para enviar, la aplicación muestra una confirmación individual; el ciudadano puede conservar el archivo local o aceptar el envío.
5. La carga usa Firebase ID token, HTTPS (salvo localhost/10.0.2.2 en desarrollo), streaming y metadatos de modo/fechas/consentimiento.
6. El backend verifica identidad Firebase, existencia y titularidad de la emergencia, consentimiento declarado, tipo MIME, fechas y tamaño. Guarda el archivo fuera de acceso público, calcula SHA-256, crea el registro y evento de auditoría.
7. El perfil muestra evidencias locales y permite decidir el envío o reintentar cargas fallidas.

## Pruebas ejecutadas ahora
Comando: `node --test tests/evidence_upload_policy.test.js tests/evidence_preview_token.test.js tests/evidence_stream_upload.test.js tests/evidence_backup.test.js`

Resultado: **4 suites aprobadas, 4/4; 0 fallidas**.
Estas pruebas cubren política de metadatos, tokens de vista previa, streaming y respaldo. No equivalen a una prueba de integración móvil real.

## Hallazgos que requieren atención

### P1 — El consentimiento de carga no es el mismo que la declaración de identidad/ubicación solicitada
- La app sí solicita autorización explícita para enviar cada archivo de evidencia.
- No se encontró en el código móvil una declaración personalizada que se genere con nombre completo y número de cédula, se presente para lectura en voz alta y grabe esa aceptación.
- Por tanto, ese requisito del proyecto sigue pendiente. No debe marcarse como completado por la existencia del diálogo “SÍ, ENVIAR”.
- Para implementarlo correctamente se necesita separar: (a) consentimiento de ubicación/uso de datos al activar SOS, (b) consentimiento opcional de captura audio/video según modo elegido, y (c) decisión individual de subir cada archivo. Cada consentimiento debe registrar versión del texto, finalidad, fecha/hora, usuario, emergencia y resultado; la grabación de voz no debe sustituir el consentimiento claro ni ser condición para pedir auxilio.

### P1 — Los archivos locales se recuperan después de interrupción, pero el ciudadano debe revisar y decidir
- La recuperación de captura interrumpida cambia el estado a `interrupted` y vuelve a `uploadConsent: ask`.
- Es correcto que no se suba automáticamente; se debe probar el acceso al archivo, reproducción, borrado y recuperación en Android/iOS.
- La política de retención local y borrado seguro debe definirse antes del piloto.

### P1 — La captura puede detenerse al pasar la app a segundo plano
- La pantalla informa que la captura se detuvo al pasar a segundo plano y solicita reactivarla.
- No debe prometerse grabación continua si el sistema operativo suspende la app. Para el piloto, documentar esta limitación y probar comportamiento por plataforma, versión y permisos.

### P1 — Validación de tamaño y límite de expediente
- El backend limita cada archivo a 100 MB, máximo 10 evidencias por expediente y 500 MB acumulados.
- La app no muestra antes de enviar una estimación del espacio/cuota restante; conviene mostrar el límite y manejar claramente respuestas 413/409.
- El cliente guarda el SHA-256 devuelto y el ID de servidor, pero debe probarse el escenario de respuesta perdida después de que el servidor ya guardó el archivo, para confirmar reintento idempotente.

### P2 — Identidad de usuario y cédula
- La carga se autentica por Firebase UID y la emergencia debe pertenecer a ese UID.
- Esto no demuestra por sí solo verificación oficial de identidad ni validez de cédula paraguaya. La integración con un proveedor oficial debe ser autorizada y comprobable; no presentar OCR o un campo de perfil como verificación oficial.

### P2 — Etiqueta visible de iOS
- El nombre visible iOS sigue como “Panic Button Flutter”; debe normalizarse a “S.O.S.PY Ciudadano” antes de distribución.

## Seguridad positiva observada
- HTTPS obligatorio fuera de entornos locales.
- Firebase ID token validado en backend.
- Comprobación de titularidad del expediente.
- Rechazo de consentimiento ausente.
- Límite de 100 MB, validación MIME/modo/fechas.
- Almacenamiento privado con ruta de propietario seudonimizada.
- SHA-256 y registro de evento de evidencia.
- Reintento idempotente por identificador de evidencia, con rechazo si el ID se reutiliza con datos distintos.
- Vista/descarga protegidas por sesión y permiso del operador, con registro de auditoría.

## Próxima ejecución
1. Añadir pruebas de contrato para los modos audio, video y audio_video y casos de reintento duplicado/respuesta perdida.
2. Diseñar e implementar el consentimiento versionado de ubicación y la declaración personalizada solicitada, con lectura/grabación voluntaria y registro de auditoría.
3. Validar reproducción y carga en Android real; después repetir en iOS con permisos y límites de segundo plano.
4. Definir política institucional de retención, acceso, exportación, borrado y cadena de custodia de evidencias.

## Estado
No se cambió código de captura ni backend en esta revisión. No se subieron datos reales ni archivos de evidencia. La rama `integration/source-import-2026-12-19` es el único destino de documentación; `main` y producción permanecen intactos.
