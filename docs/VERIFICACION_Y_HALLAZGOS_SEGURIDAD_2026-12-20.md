# Verificacion tecnica y hallazgos de seguridad — 2026-12-20

## Alcance ejecutado
Verificacion repetida sobre la copia local recuperada `SOS.PY_FINAL_INTEGRADO`.

- Sintaxis Node del backend: PASS.
- Pruebas Node: 19/19 PASS.
- Pruebas SQLite aisladas e integracion relacional: 10/10 PASS.
- TypeScript: SKIP; no esta instalado `node_modules/.bin/tsc`.
- Flutter analyze/build: SKIP; Flutter SDK no esta instalado en el entorno.

Estos resultados son locales. No equivalen a CI, pruebas en dispositivos, pruebas con Firebase/OpenAI reales, pentest ni certificacion de produccion.

## Integridad de fuentes centrales locales
- `dashboard/emergency-dashboard-master/server.js`: 128991 bytes; SHA-256 `c251193793c03171a68619f367f22a6b7f8c83f5ac0b4363413af00975f2ac8e`.
- `dashboard/emergency-dashboard-master/database.js`: 66117 bytes; SHA-256 `431e058a4dc66dff0e763fec16193886a416caa17551cdb6d859fc3060bea76a`.
- ZIP recuperado: integridad comprobada con `unzip -t`; 567 entradas archivadas.

## Hallazgo de seguridad bloqueante en app ciudadana
La implementacion local actual de `StorageService` persiste CI y contrasena en `SharedPreferences` mediante las claves `biometric_ci` y `biometric_pass`. `AuthService.login` vuelve a guardar la contrasena si la opcion biometrica esta habilitada y `LoginScreen` la recupera para iniciar sesion tras autenticacion local.

Esto significa que la contrasena Firebase queda almacenada como texto en preferencias ordinarias, no en almacenamiento seguro del sistema. No debe considerarse lista para un piloto con datos reales hasta sustituir este mecanismo por una sesion/token revocable protegido y autenticacion local como desbloqueo, eliminar las credenciales persistidas y probar migracion/limpieza en Android e iOS. La correccion requiere validacion Flutter en ambos sistemas.

## Configuracion del backend
El backend exige `SOSPY_JWT_SECRET` de al menos 32 caracteres y toma credenciales de variables de entorno. No se encontraron archivos locales con nombres comunes de secretos (`.env`, claves PEM, JSON service account) en el barrido ejecutado. Esto no sustituye un escaneo completo de secretos del repositorio.

## Estado de publicacion
Al momento de este registro, la rama de integracion aun no contiene los archivos centrales `server.js` y `database.js` en las rutas arriba indicadas. Las fuentes originales se verificaron localmente, pero no se afirma que esten publicadas en GitHub.

## Siguientes acciones
1. Publicar los dos archivos centrales originales sin transformacion y verificar sus SHA-256 tras descarga.
2. Corregir el almacenamiento de contrasenas biometrico y validar Flutter en Android/iOS.
3. Instalar dependencias reproducibles y habilitar CI para backend, SQLite, TypeScript y ambas apps.
4. Ejecutar pruebas de autorizacion/propiedad REST y Socket.IO, migraciones desde cero y desde base previa, backups/restore y flujo ciudadano → 911 → unidad → evidencia.
5. Mantener `main` y produccion intactas hasta aprobacion y pruebas institucionales.
