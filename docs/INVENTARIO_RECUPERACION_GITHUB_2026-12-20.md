# Inventario de recuperación de GitHub y fuentes S.O.S.PY

**Corte:** 20/12/2026  
**Repositorio privado:** `Ferreira1823/S.O.S.-PY-FINAL`  
**Base ZIP recuperada:** `DOC-20261220-WA0021.zip`  
**SHA-256:** `e494314b13767517561d65090e03a114146a8fc09c69e2b0c1243f1cbbb86dfc`

## 1. Repositorio y ramas recuperadas

Se verificó acceso de lectura/escritura al repositorio privado y se enumeraron las tres ramas:

| Rama | Commit observado | Archivos del árbol |
|---|---|---:|
| `main` | `df9bd9912d69eb80ed2249e642ab1df9954dc020` | 18 |
| `integration/source-import-2026-12-19` | `f8e0f79b4aabfd0739bac9617fec594d686399fc` | 91 |
| `integration/unification-audit-2026-12-20` | `4e2c8fb53f49e6f39d208ca7295de54bf95bf435` | 95 |

La rama de integración está 92 commits por delante de `main`. Se preservaron `main` y la rama de integración original. La rama de auditoría se creó desde la integración original y contiene 12 commits propios de documentación, inventario, trazabilidad y Plan Maestro; no incorpora todavía la importación masiva de los archivos del ZIP.

## 2. Comparación de inventarios de archivos

Comparación por ruta entre el ZIP recuperado (481 archivos) y el árbol de integración de GitHub (91 archivos):

| Categoría | Cantidad | Interpretación |
|---|---:|---|
| Rutas presentes en ambos | 50 | 23 idénticas por Git blob SHA-1; 27 con contenido diferente. |
| Solo en el ZIP | 431 | Fuentes, recursos, documentación y archivos móviles/dashboard todavía no presentes en la rama de integración. |
| Solo en GitHub | 41 | Documentos de auditoría, workflows y pruebas/gates añadidos durante la integración remota; deben conservarse. |

La comparación criptográfica exacta de los 50 pares comunes ya se ejecutó: 23 coinciden byte a byte (Git blob SHA-1) y 27 no. Los 27 distintos requieren diff semántico por archivo; no se debe copiar encima de ellos sin revisión.

## 3. Resultado inicial de comparación de contenido

Los 27 archivos distintos incluyen README/.gitignore, configuración del dashboard, autenticación móvil, servicios de emergencia/ubicación/notificaciones, almacenamiento ciudadano, biometría y app policial/outbox. La diferencia de hash demuestra que los contenidos no son iguales, pero no determina por sí sola cuál es más reciente o correcto.

Hallazgo de seguridad relevante: la versión de `storage_service.dart` de GitHub contiene métodos que guardan CI y contraseña biométrica en `SharedPreferences`; el ZIP base elimina esas claves heredadas al inicializar y no vuelve a persistirlas, además de serializar operaciones de la cola crítica. Se debe conservar esta corrección del ZIP y revisar su migración/UX con pruebas. El outbox policial del ZIP y el de GitHub son variantes diferentes: GitHub conserva resultados por ID de evento (enviados/rechazados/pendientes) y el ZIP expone solo contadores agregados. Ambas fuentes visibles usan almacenamiento v1 y limpian la cola al cerrar sesión, mientras el informe 11.2 describe un esquema cifrado v2 segregado por identidad/servidor. Por lo tanto, la integración debe conservar la confirmación individual por evento de GitHub y resolverla con el aislamiento cifrado v2 de 11.2; no se debe reemplazar la app policial por el ZIP sin esa conciliación.

## 4. Componentes identificados en el ZIP

- Dashboard y backend: `dashboard/emergency-dashboard-master/`.
- App ciudadana Flutter: `mobile/panic_button_flutter-master/`, con fuentes y scaffolds nativos Android/iOS.
- App policial Flutter: `mobile/police_response_app/`, con código Dart y fragmentos de plataforma; requiere completar/verificar scaffolds nativos.
- Documentación de fases y pasos: Fases 1–6, pasos de Fase 6 hasta 37, con hueco de numeración 29 que debe cotejarse con historial.
- Scripts de verificación y preparación.

## 5. Material GitHub exclusivo que debe conservarse

La rama de integración contiene 41 rutas no presentes en el ZIP, entre ellas:
- Workflows CI `.github/workflows/sospy-ci.yml` y `.github/workflows/verify.yml`.
- Prueba/gates de despacho manual y documento `BLOQUE7_GATES_PILOTO_CONTROLADO_2027-01-15.md`.
- Auditorías del circuito SOS–911–policía, evidencia/consentimiento, plataformas nativas, seguridad de publicación y validación CI.
- Registros de cierre de backend/base de datos y estado de importación.
- `mobile/police_response_app/test/police_outbox_test.dart`.

Estos archivos no deben perderse al completar la importación del ZIP.

## 6. Historial de trabajo recuperado

La comparación GitHub confirma una línea de trabajo incremental: CI multiplataforma, exclusión de secretos, importación progresiva de backend y servicios ciudadanos, cola offline policial, pruebas de resultados por evento, auditorías de seguridad y gates de piloto. La integración original conserva su historial de commits; no se debe reemplazar por un ZIP aplanado.

## 7. Informe privado 11.2

El informe de Richard `SOSPY_Informe_Unificacion_2026-12-20.md` declara que se unificaron cambios de una versión privada 11.2 con el ZIP de regresión, usando un antecesor común del 17/12 y preservando archivos anteriores. Identifica la huella SHA-256 de esa versión como:

`7fbf3e9c3938ac8e2cb90c035d2989f73a6bb82ffbd6656aa6b79ef26c6393db`

El informe reporta resultados adicionales de Node, SQLite/restauración, React/Jest, E2E y Flutter. Son resultados comunicados por el informe de Richard; no se reprodujeron en esta sesión. El archivo fuente 11.2 y el directorio `controles_fase11` no están presentes en el ZIP recuperado ni en el árbol de GitHub examinado. Por tanto, la revisión de 11.2 queda identificada pero no verificada contra sus archivos originales; no se deben inventar ni reconstruir sus cambios.

## 8. Integridad, seguridad y límites

- El ZIP pasó `unzip -t` y contiene 574 entradas/481 archivos.
- La ejecución local del script incluido aprobó sintaxis Node, 19 archivos de pruebas Node y 10 scripts SQLite.
- TypeScript/React y Flutter se omitieron en esta ejecución por falta de dependencias/SDK.
- La auditoría previa detectó un `firebase.json` con IDs de proyecto que requiere confirmar titularidad antes de publicarlo. Se excluyen secretos, archivos de entorno, configuraciones Firebase privadas, bases de datos locales, datos personales, certificados y claves de firma.
- No se declara producción, despliegue, conexión real con 911/CCTV ni uso en emergencias reales.

## 9. Estado de cambios remotos

- `main`: sin modificaciones por este trabajo.
- `integration/source-import-2026-12-19`: sin modificaciones por este trabajo.
- Rama de auditoría: incorpora informe de continuidad, inventario, matriz de trazabilidad, Plan Maestro v0.1 y correcciones del README.
- PR #1 abierta en borrador hacia la rama de integración original; no fusionada.

## 10. Secuencia de unificación

1. Obtener y verificar el paquete privado 11.2 identificado por la huella anterior cuando esté disponible en el material de trabajo; hasta entonces, conservarlo como fuente pendiente.
2. Revisar semánticamente los 27 pares con contenido distinto; los 23 pares idénticos ya se verificaron por Git blob SHA-1.
3. Clasificar los 431 archivos solo del ZIP: fuente, recurso, documentación, configuración privada, dato local, artefacto generado o archivo descartable.
4. Conservar los 41 archivos exclusivos de GitHub.
5. Resolver conflictos por módulo con pruebas de regresión, sin sobrescritura ciega.
6. Incorporar el árbol saneado en una rama de integración maestra y verificar cada commit, manifiesto y resultado CI.
