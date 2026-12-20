# Bloque central de datos y servidor — validación local

**Fecha:** 20 de diciembre de 2026  
**Rama objetivo:** `integration/source-import-2026-12-19`  
**Paquete de trabajo:** `SOS.PY_FINAL_INTEGRADO`

## Resultado reproducido

Se ejecutó desde la raíz de la copia saneada:

```bash
bash scripts/verify-sospy.sh
```

Resultados observados en esta ejecución:

- Sintaxis Node.js del backend: PASS.
- Pruebas unitarias Node.js: 19/19 PASS.
- Pruebas SQLite aisladas e integración relacional: 10/10 PASS.
- TypeScript/React: SKIP; faltan dependencias npm del dashboard.
- Flutter analyze/build: SKIP; Flutter SDK no está instalado.

Además, `node --check` se ejecutó directamente sobre `dashboard/emergency-dashboard-master/database.js` y `server.js`: ambos PASS.

## Archivos centrales recuperados

- `dashboard/emergency-dashboard-master/database.js` — 66,117 bytes.
- `dashboard/emergency-dashboard-master/server.js` — 128,991 bytes.
- `dashboard/emergency-dashboard-master/package.json` — manifiesto del panel/backend.

Los archivos existen en la copia local saneada. La consulta a la rama remota confirmó que `database.js` todavía no está publicado allí; el servidor y la base de datos completos no deben darse por incorporados al repositorio hasta verificar sus blobs en GitHub.

## Alcance de las pruebas SQLite

La suite cubre esquema, transacciones, evidencias, snapshots AI, backups, migraciones, integridad, uniones de ubicación de unidades policiales y una integración relacional del sistema. Son pruebas automatizadas sobre SQLite aislado; no equivalen a levantar el servidor HTTP real con dependencias instaladas ni a probar Firebase, FCM/APNs, Socket.IO entre dispositivos o servicios institucionales.

## Bloqueos para declarar el bloque terminado

1. Publicar íntegramente y verificar los blobs de `database.js`, `server.js`, pruebas y dependencias no sensibles en la rama de integración.
2. Instalar dependencias npm de forma reproducible y ejecutar el servidor real contra una base de pruebas temporal.
3. Ejecutar pruebas API/Socket.IO de extremo a extremo: autenticación, SOS idempotente, persistencia, ACK, ubicación, asignación policial, estados, evidencias y auditoría.
4. Probar concurrencia, reintentos, recuperación de backup y restauración.
5. Ejecutar la misma suite desde GitHub Actions con fallos explícitos; un paso SKIP nunca debe contabilizarse como prueba aprobada.

## Seguridad y límites

No incluir secretos, tokens, claves Firebase, archivos `.env`, credenciales ni datos reales. Mantener almacenamiento de evidencias privado y separado de los datos relacionales. La operación con información real requiere autorización institucional, revisión jurídica, hardening y pruebas independientes.

**Conclusión:** la base de datos SQLite y las pruebas de integración relacional pasan localmente. El servidor HTTP central y la prueba integral de todos los componentes aún no están validados. Esta nota no declara el sistema listo para producción ni para atender emergencias reales.
