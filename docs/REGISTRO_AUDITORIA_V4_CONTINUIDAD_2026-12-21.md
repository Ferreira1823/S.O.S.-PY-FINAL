# SOSPY — Registro de auditoría y continuidad V4

**Fecha:** 21/12/2026  
**Repositorio:** `Ferreira1823/S.O.S.-PY-FINAL`  
**Rama de registro:** `audit/sospy-v4-reconciliation-2026-12-21`  
**Base:** `integration/backend-monitoring-e2e-2026-12-21`  
**Objetivo de piloto:** 15/01/2027 (condicionado; no es autorización de operación real).

## 1. Integridad y comparación de los ZIP disponibles

Se materializaron y verificaron los tres archivos de la Biblioteca:

| Archivo | Bytes | Entradas ZIP | Archivos regulares | SHA-256 |
|---|---:|---:|---:|---|
| `SOSPY_INTEGRADO_CONTINUIDAD_2026-12-21_V4.zip` | 8,999,761 | 578 | 485 | `6551b1c8a83672b4965048731bb2e2b035273703d4a946e7539d260869983e95` |
| `SOSPY_INTEGRADO_CONTINUIDAD_2026-12-21_V4_AUDITADO.zip` | 8,999,772 | 578 | 485 | `a617d6daa4306273b42b3fc245ec08320c0c9c3637d7e0b1b23217086228449e` |
| `SOSPY_INTEGRADO_CONTINUIDAD_2026-12-21_V4_REAUDITADO.zip` | 9,001,438 | 579 | 486 | `0fbac6ebd709b295c38eec3480c9f9def1551b025c9a9c82b7d3dcf3f4913895` |

Los tres ZIP superaron `ZipFile.testzip()` sin miembros corruptos.

Comparación de contenido por ruta y SHA-256:
- V4 original → V4 auditado: mismas 485 rutas; solo cambió `scripts/verify-sospy.sh`.
- V4 auditado → V4 re-auditado: se añadió `docs/INFORME_AUDITORIA_REANUDACION_2026-12-21.md` y cambió `verify-sospy.sh` de la raíz.
- No se detectaron rutas eliminadas en estas comparaciones.

La corrección del verificador raíz hace que `ROOT_DIR` apunte al directorio del propio script, coherente con sus rutas relativas. Esto corrige la ejecución desde la raíz del paquete; no equivale a reconciliar el ZIP completo con GitHub.

## 2. Pruebas reproducidas sobre V4 re-auditado

Ejecutado desde `SOS.PY_FINAL_INTEGRADO/`:

- Sintaxis Node del backend: PASS.
- Pruebas Node: 19 PASS.
- Pruebas SQLite Python: 11 PASS.
- Verificador: exit code 0.
- TypeScript/React: SKIP; dependencias del dashboard no instaladas.
- Flutter analyze/test/build: SKIP; Flutter/Dart SDK no disponible.

La suite SQLite Python no sustituye una prueba del método JavaScript `createEmergencyEvidenceRecordWithinLimits()` contra el driver Node `sqlite3` real. Esa integración continúa pendiente. Tampoco se ejecutaron pruebas con Firebase/OpenAI reales, dispositivos físicos ni E2E institucional.

## 3. Cámaras y micrófonos — estado real encontrado

### App ciudadana
- El paquete declara dependencias `camera` y `record`; AndroidManifest declara permisos de cámara y micrófono.
- Existe `EvidenceCaptureService` con modos `none`, `audio`, `video` y `audio_video`.
- La app muestra un indicador de captura y permite detenerla.
- La captura se detiene al pasar la app a estado `paused`; por tanto, no se debe describir como grabación continua en segundo plano. La documentación de pantalla también avisa de esta limitación.
- Los archivos se guardan inicialmente en el directorio privado de la app y la carga pregunta al ciudadano por cada evidencia.
- No se verificó cifrado de los archivos locales ni hash local previo a la carga. El servidor calcula SHA-256 durante la recepción.
- **Defecto de titularidad a corregir:** al iniciar se guarda el UID en `activeEvidence`, pero al detener la grabación el registro final vuelve a leer el usuario activo. Si la cuenta cambia durante la captura, puede asociarse incorrectamente la evidencia a la cuenta nueva. El flujo de carga tampoco verifica explícitamente que `evidence.userUid` coincida con el UID autenticado antes de transmitir. Debe corregirse y probarse antes de habilitar cargas multiusuario.

### Audio del operador e IA
- El micrófono del operador se inicia manualmente desde la interfaz web.
- La grabación está limitada a 30 segundos/20 MB; permanece en memoria hasta que el operador pulsa «Transcribir».
- La transcripción requiere revisión/corrección humana antes de enviarse al asistente.
- No hay escucha continua ni grabación oculta documentada.
- El uso de proveedor externo requiere configuración y aprobación institucional; no se ha probado con clave ni dispositivo real.

### Cámaras institucionales y fuentes externas
- No se encontró integración real de CCTV, streams institucionales, 911 ni bases policiales externas.
- La IA no debe hacer identificación facial masiva, atribuir identidad por voz ni convertir coincidencias en decisiones de despacho/detención.
- Cualquier integración futura exige fuente/API oficial, autorización, finalidad, alcance, auditoría, retención y revisión humana.

## 4. Siete bloques — estado de continuidad

| Bloque | Estado en este corte | Próxima puerta |
|---|---|---|
| 1. Fuente maestra y regresión | En auditoría; ZIP verificado, conciliación completa con GitHub y 11.2 aún abierta | Comparación semántica por ruta, hashes y resolución de conflictos |
| 2. Backend y monitoreo | Pruebas Node/SQLite aisladas PASS; integración Node/SQLite y build pendientes | Driver real, build, smoke HTTP y autorización por expediente |
| 3. App ciudadana | Código de captura y consentimiento presente; ownership y validación Flutter pendientes | Corregir UID inmutable, cifrado/hash, Flutter tests y dispositivos |
| 4. App policial | Código y políticas presentes; analyze/build y dispositivos pendientes | SDK Flutter, scaffolds/plataformas, pruebas de cuenta y notificaciones |
| 5. Servicios de prueba | Arquitectura preparada; proveedores reales no validados | Staging autorizado para Firebase/FCM/Storage/HTTPS y proveedor IA |
| 6. Seguridad y operación | Políticas y respaldos documentados; revisión independiente y restauración de despliegue pendientes | Revisión de seguridad, secretos, retención, backup/restore y runbooks |
| 7. Integración institucional y piloto | No habilitado | Acuerdos, APIs, autorización escrita, capacitación y decisión GO/NO-GO |

El Plan Maestro registra como línea base una diferencia histórica de 50 rutas comunes, 431 rutas solo en ZIP y 41 solo en GitHub; 23 pares idénticos y 27 pares distintos. Esos conteos deben reproducirse contra el HEAD actual y la fuente 11.2 antes de cerrar el bloque 1. La fuente binaria 11.2 no se encontró entre los archivos disponibles en esta auditoría.

## 5. Reglas de publicación y continuidad

- `main` no se modifica en esta etapa.
- Este registro se publica en una rama de auditoría aislada.
- No se importa el ZIP completo sobre GitHub hasta clasificar diferencias y excluir secretos, configuraciones privadas, bases locales y datos personales.
- A partir de cada bloque cerrado, publicar commit con archivos, pruebas, hashes y estado; abrir/actualizar PR para revisión. No fusionar a `main` ni desplegar sin autorización específica.
- No elevar el porcentaje global del 45% conservador hasta cerrar puertas reproducibles; este registro no cambia el porcentaje.

## 6. Próximas acciones técnicas

1. Corregir la titularidad de evidencia ciudadana para que el UID de inicio sea inmutable hasta detener/cerrar y exigir coincidencia de UID al cargar.
2. Añadir pruebas de regresión para cambio de cuenta durante captura, recuperación interrumpida y bloqueo de carga por titular distinto.
3. Definir cifrado local, hash y política de retención sin afectar la continuidad del SOS.
4. Instalar toolchains/dependencias en un entorno compatible y ejecutar Flutter, TypeScript y SQLite Node real.
5. Reproducir la matriz ZIP/GitHub actual, recuperar 11.2 si está disponible y publicar la unificación selectiva por bloques.

**Conclusión:** V4 re-auditado está íntegro y su verificador raíz funciona; 19 pruebas Node y 11 SQLite pasan. La captura ciudadana existe en código pero se limita a primer plano y tiene una brecha de titularidad que debe corregirse. La integración institucional, los builds móviles y el piloto aún no están aprobados.
