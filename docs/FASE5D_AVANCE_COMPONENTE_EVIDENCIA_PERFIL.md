# S.O.S PY FINAL — JORGE FERREIRA
## Informe de avance técnico — Componente 4: SOS PY Evidencia y perfil ciudadano

**Fecha:** 19-12-2026  
**Componente:** captura, almacenamiento local, consentimiento de subida y consulta de evidencias desde el perfil ciudadano, con acceso autorizado desde el Dashboard/911.  
**Estado:** mejoras de privacidad, propiedad por usuario y gestión de evidencias aplicadas en la copia de trabajo. No se declara terminado: faltan pruebas Flutter, compilación, validación de Firebase real y pruebas físicas.

## 1. Flujo funcional identificado

1. El ciudadano configura previamente si desea captura de audio, video, audio+video o ninguna captura.
2. Al activar un SOS desde la app visible, la captura elegida se inicia automáticamente.
3. La evidencia se guarda primero en el directorio privado de la aplicación.
4. Al detener la captura, se registra modo, emergencia, propietario, fechas, tamaño, estado y decisión de carga.
5. El ciudadano puede revisar los metadatos desde su perfil y decidir individualmente si desea enviar cada archivo.
6. El servidor valida la identidad del ciudadano y que la emergencia le pertenezca.
7. El Dashboard muestra la evidencia del expediente a los roles operativos autorizados, con vista previa mediante ticket temporal.

## 2. Cambios aplicados en la app ciudadana

1. **Metadatos por UID:** lista de evidencias, captura activa y modo de captura se almacenan en `flutter_secure_storage` bajo claves separadas por UID. Se evita que las cuentas que usan un mismo teléfono vean o suban evidencias de otro ciudadano.
2. **Migración:** se migran los metadatos heredados de SharedPreferences a almacenamiento seguro cuando incluyen un `userUid` identificable. Se elimina la preferencia global de modo de captura para que cada ciudadano vuelva a elegirla; así no se activa por accidente la preferencia de una cuenta anterior.
3. **Captura recuperable:** se guarda el marcador de captura antes de iniciar cámara/micrófono, con `clientEvidenceId` estable. Al reiniciar la app se intenta recuperar un archivo interrumpido, validando que esté dentro del directorio privado y que tenga contenido.
4. **Modo desactivado:** `none` ya no inicia una sesión de captura vacía.
5. **Propiedad antes de subir:** `EvidenceUploadService` exige que el UID autenticado coincida con `userUid` de la evidencia. Las solicitudes automáticas pendientes se filtran por el UID actual.
6. **Destino seguro:** la subida utiliza la misma política de URL del Dashboard: HTTPS remoto y HTTP solo para entornos locales de desarrollo; no se permiten credenciales, query strings, fragmentos ni rutas adicionales.
7. **Validación del archivo:** solo se suben archivos dentro del directorio privado de evidencias, de 1 byte a 100 MB, con MIME y fechas validadas por el servidor.
8. **Reintentos:** se registra `uploadStartedAt`; si la app se cierra durante una subida y queda en estado `uploading`, después de diez minutos puede ofrecer reintentar. Una decisión previa de no subir no vuelve a generar una ventana emergente automática.
9. **Perfil:** se muestran las seis evidencias más recientes y existe una opción para ver todas. Cada elemento conserva su estado: local, pendiente, interrumpida, enviada o fallida.
10. **Control del ciudadano:** cada evidencia ofrece una acción de decisión/envío y una acción para eliminar la copia local. Si ya se envió, el aviso aclara que borrar el archivo del teléfono no elimina la copia del centro de monitoreo.
11. **Datos médicos:** el registro nuevo parte con `shareMedical=false`, no asigna un grupo sanguíneo predeterminado y exige marca temporal de consentimiento para incluir datos médicos en el expediente SOS. El valor «No especificado» y campos médicos vacíos se excluyen del payload.
12. **Backup Android:** se desactivó el backup automático de la app mediante `android:allowBackup="false"`.

## 3. Cambios del backend y Dashboard

- La política de carga ahora admite los IDs normales `EMG_...` y los IDs de activación en segundo plano `EMG_BG_...`.
- Se añadió una prueba de política que confirma que ambos formatos son aceptados y que se mantienen las validaciones de consentimiento, MIME, fechas y tamaño.
- Se conserva la validación de propietario: el UID autenticado debe coincidir con el propietario de la emergencia.
- La evidencia se almacena en el volumen privado del servidor; el Dashboard utiliza tickets temporales de vista previa y controles de permisos para reproducir/consultar el contenido.
- Se mantienen las pruebas existentes de carga en streaming, permisos de vista previa y respaldo de evidencias.

## 4. Validaciones ejecutadas

- Suite completa del backend: 20/20 pruebas Node PASS.
- Suite SQLite: 10/10 pruebas PASS.
- `evidence_upload_policy.test.js`: PASS, incluyendo `EMG_BG_...`.
- YAML de `pubspec.yaml` y workflow CI: PASS.
- XML de `AndroidManifest.xml`: PASS.
- Comprobaciones estáticas: PASS para separación por UID, almacenamiento seguro de metadatos, consentimiento, límite de tamaño, URL segura, reintentos, listado de seis recientes, borrado local, minimización médica y directorio privado.
- **Flutter analyze, flutter test y APK: NO EJECUTADOS**, porque Flutter/Dart no están instalados en el entorno.

## 5. Decisiones de privacidad aplicadas

- El modo de captura pertenece al ciudadano, no al dispositivo compartido.
- La captura y la subida son decisiones distintas: elegir audio/video no equivale a aceptar la carga al servidor.
- No se sube evidencia de otra cuenta aunque su archivo permanezca en el mismo teléfono.
- El ciudadano puede conservar el archivo local o eliminar la copia local.
- Los datos médicos solo se incluyen con consentimiento explícito verificable.
- Android no realiza backup automático de la app.

## 6. Limitaciones y riesgos todavía abiertos

1. **Cifrado del archivo:** los metadatos están en almacenamiento seguro, pero el archivo multimedia todavía no tiene cifrado AES propio. Se guarda en el sandbox privado de la app y se beneficia del cifrado del dispositivo; falta cifrado a nivel de archivo.
2. **iOS:** falta excluir explícitamente el directorio de evidencias de backups iCloud y validar la protección de archivos en iOS.
3. **Segundo plano:** la captura de cámara/micrófono se detiene al pasar la app a segundo plano. Si el SOS se activa por botón físico o sacudida con la app en segundo plano, el SOS y la ubicación pueden continuar, pero esta versión no inicia captura multimedia desde ese contexto.
4. **Duración `until_stop`:** la captura permanece activa mientras la app está visible hasta que se detiene o termina la emergencia; la suspensión en segundo plano es una limitación pendiente frente a la expectativa de captura continua.
5. **Retención en servidor:** falta formalizar con la institución plazos de conservación, borrado, acceso, exportación y cadena de custodia.
6. **Pruebas físicas:** falta probar archivos largos, interrupción por llamada, falta de espacio, reinicio, batería, permisos revocados, subida interrumpida y recuperación.
7. **Vista ciudadana:** el perfil muestra metadatos y acciones, pero todavía no incorpora un reproductor integrado para previsualizar audio/video antes de decidir la subida.

## 7. Pendientes para completar el componente

1. Ejecutar Flutter analyze/tests y compilar APK.
2. Implementar cifrado de archivos multimedia en reposo y rotación/recuperación de claves.
3. Definir política institucional de retención y borrado en el servidor.
4. Implementar exclusión de backups y protección de archivos en iOS.
5. Diseñar un servicio foreground nativo de captura con cámara/micrófono y notificación persistente, sujeto a permisos y restricciones de Android; validar legalidad y consentimiento antes de habilitarlo.
6. Añadir vista previa local en el perfil, sin subir el archivo.
7. Ejecutar pruebas end-to-end desde la app hasta el panel 911 con usuarios de prueba y dispositivos físicos.

## 8. Conclusión

El componente de evidencias ya dispone de una gestión más segura por ciudadano, decisiones de carga por archivo, reintentos de subida interrumpida, recuperación de grabaciones, visualización de las seis más recientes y eliminación de copias locales. También se corrigió la incompatibilidad de los IDs de emergencia generados en segundo plano con la política del servidor.

**No se declara terminado ni certificado.** La protección criptográfica del archivo, la captura multimedia en segundo plano, la validación iOS, los plazos de retención y las pruebas físicas siguen pendientes.