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
| `integration/unification-audit-2026-12-20` | `57a2381ad6069bfbf87978fc223724db44d56ff2` | 91 |

La rama de integración está 92 commits por delante de `main`. Se preservaron `main` y la rama de integración original. La rama de auditoría se creó desde la integración original y contiene dos commits de documentación/rectificación.

## 2. Comparación de inventarios de archivos

Comparación por ruta entre el ZIP recuperado (481 archivos) y el árbol de integración de GitHub (91 archivos):

| Categoría | Cantidad | Interpretación |
|---|---:|---|
| Rutas presentes en ambos | 50 | Debe verificarse igualdad de contenido; coincidir en ruta no significa coincidir en contenido. |
| Solo en el ZIP | 431 | Fuentes, recursos, documentación y archivos móviles/dashboard todavía no presentes en la rama de integración. |
| Solo en GitHub | 41 | Documentos de auditoría, workflows y pruebas/gates añadidos durante la integración remota; deben conservarse. |

Esta comparación es un inventario de rutas, no un diff binario/semántico de los 50 pares comunes. No se debe copiar encima de ellos sin comparación de contenido y revisión.

## 3. Componentes identificados en el ZIP

- Dashboard y backend: `dashboard/emergency-dashboard-master/`.
- App ciudadana Flutter: `mobile/panic_button_flutter-master/`, con fuentes y scaffolds nativos Android/iOS.
- App policial Flutter: `mobile/police_response_app/`, con código Dart y fragmentos de plataforma; requiere completar/verificar scaffolds nativos.
- Documentación de fases y pasos: Fases 1–6, pasos de Fase 6 hasta 37, con hueco de numeración 29 que debe cotejarse con historial.
- Scripts de verificación y preparación.

## 4. Material GitHub exclusivo que debe conservarse

La rama de integración contiene 41 rutas no presentes en el ZIP, entre ellas:
- Workflows CI `.github/workflows/sospy-ci.yml` y `.github/workflows/verify.yml`.
- Prueba/gates de despacho manual y documento `BLOQUE7_GATES_PILOTO_CONTROLADO_2027-01-15.md`.
- Auditorías del circuito SOS–911–policía, evidencia/consentimiento, plataformas nativas, seguridad de publicación y validación CI.
- Registros de cierre de backend/base de datos y estado de importación.
- `mobile/police_response_app/test/police_outbox_test.dart`.

Estos archivos no deben perderse al completar la importación del ZIP.

## 5. Historial de trabajo recuperado

La comparación GitHub confirma una línea de trabajo incremental: CI multiplataforma, exclusión de secretos, importación progresiva de backend y servicios ciudadanos, cola offline policial, pruebas de resultados por evento, auditorías de seguridad y gates de piloto. La integración original conserva su historial de commits; no se debe reemplazar por un ZIP aplanado.

## 6. Informe privado 11.2

El informe de Richard `SOSPY_Informe_Unificacion_2026-12-20.md` declara que se unificaron cambios de una versión privada 11.2 con el ZIP de regresión, usando un antecesor común del 17/12 y preservando archivos anteriores. Identifica la huella SHA-256 de esa versión como:

`7fbf3e9c3938ac8e2cb90c035d2989f73a6bb82ffbd6656aa6b79ef26c6393db`

El informe reporta resultados adicionales de Node, SQLite/restauración, React/Jest, E2E y Flutter. Son resultados comunicados por el informe de Richard; no se reprodujeron en esta sesión. El archivo fuente 11.2 y el directorio `controles_fase11` no están presentes en el ZIP recuperado ni en el árbol de GitHub examinado. Por tanto, la revisión de 11.2 queda identificada pero no verificada contra sus archivos originales; no se deben inventar ni reconstruir sus cambios.

## 7. Integridad, seguridad y límites

- El ZIP pasó `unzip -t` y contiene 574 entradas/481 archivos.
- La ejecución local del script incluido aprobó sintaxis Node, 19 archivos de pruebas Node y 10 scripts SQLite.
- TypeScript/React y Flutter se omitieron en esta ejecución por falta de dependencias/SDK.
- La auditoría previa detectó un `firebase.json` con IDs de proyecto que requiere confirmar titularidad antes de publicarlo. Se excluyen secretos, archivos de entorno, configuraciones Firebase privadas, bases de datos locales, datos personales, certificados y claves de firma.
- No se declara producción, despliegue, conexión real con 911/CCTV ni uso en emergencias reales.

## 8. Estado de cambios remotos

- `main`: sin modificaciones por este trabajo.
- `integration/source-import-2026-12-19`: sin modificaciones por este trabajo.
- Rama de auditoría: incorpora el informe de continuidad y corrección del README.
- PR #1 abierta en borrador hacia la rama de integración original; no fusionada.

## 9. Secuencia de unificación

1. Obtener y verificar el paquete privado 11.2 identificado por la huella anterior cuando esté disponible en el material de trabajo; hasta entonces, conservarlo como fuente pendiente.
2. Comparar contenido de los 50 pares de rutas comunes.
3. Clasificar los 431 archivos solo del ZIP: fuente, recurso, documentación, configuración privada, dato local, artefacto generado o archivo descartable.
4. Conservar los 41 archivos exclusivos de GitHub.
5. Resolver conflictos por módulo con pruebas de regresión, sin sobrescritura ciega.
6. Incorporar el árbol saneado en una rama de integración maestra y verificar cada commit, manifiesto y resultado CI.
