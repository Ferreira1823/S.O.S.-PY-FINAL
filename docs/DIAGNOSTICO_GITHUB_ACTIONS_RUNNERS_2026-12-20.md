# Diagnóstico de GitHub Actions y asignación de runners

**Fecha:** 20/12/2026  
**Repositorio:** `Ferreira1823/S.O.S.-PY-FINAL`  
**Rama de auditoría:** `integration/unification-audit-2026-12-20`

## Resultado comprobado

El workflow `.github/workflows/verify.yml` está en estado `active` y sus cuatro jobs usan etiquetas estándar:
- `ubuntu-latest` para backend/SQLite, validación Flutter y Android.
- `macos-latest` para compilación iOS sin firma.

Las ejecuciones #126, #130, #137 y el reintento de #137 terminan con los jobs en `failure`, pero la API de GitHub informa `runner_id=0`, nombre de runner vacío y lista `steps=[]`. Las ejecuciones concluyen en aproximadamente 2–8 segundos. La descarga de logs devuelve `BlobNotFound`, consistente con jobs que nunca llegaron a iniciar en una máquina.

El workflow figura como activo. No se encontró en el YAML un label de runner personalizado ni una instrucción de shell que explique un fallo simultáneo anterior al primer paso.

## Conclusión técnica

**No es un error de compilación ni una prueba fallida del código:** GitHub no asignó runners a esos jobs. La evidencia no permite determinar desde la API disponible si la causa es cuota/minutos de Actions, límite de gasto, política de Actions del repositorio/cuenta o una incidencia de disponibilidad del servicio. No se debe cambiar el código de las apps para intentar corregir un fallo que ocurre antes del checkout.

## Verificación necesaria en la cuenta GitHub

1. Abrir **Settings → Actions → General** del repositorio y confirmar que las Actions estén permitidas y que la política permita las acciones usadas en los workflows (`actions/checkout`, `actions/setup-node`, `actions/setup-python`, `actions/setup-java`, `subosito/flutter-action` y `actions/upload-artifact`).
2. Revisar **Settings → Billing & licensing → Usage** (o el apartado de facturación de la cuenta) y comprobar minutos de GitHub Actions disponibles y límites de gasto para runners alojados, tanto Ubuntu como macOS.
3. Abrir la ejecución #137 y confirmar que el mensaje de cada job sea de cuota/política/runner. Si el panel muestra una incidencia del servicio, esperar la recuperación y reintentar; no modificar código fuente.

## Diagnóstico adicional incorporado

Se añadió `.github/workflows/runner-health.yml`, un workflow mínimo que solo solicita `ubuntu-latest` y registra versiones de Node, npm y Python. Su propósito es separar disponibilidad de runner de la configuración Flutter/Android/iOS. Debe ejecutarse desde la pestaña Actions una vez que la cuenta permita runners; no sustituye el workflow de validación.

## Validación de código que sí se pudo ejecutar

Sobre el ZIP recuperado `DOC-20261220-WA0021.zip`, ejecutando `scripts/verify-sospy.sh`:
- Sintaxis backend Node: PASS.
- 19 pruebas Node: PASS.
- 10 pruebas SQLite: PASS.
- Build React/TypeScript: SKIP por dependencias no instaladas.
- Flutter analyze/build: SKIP porque el SDK Flutter no está instalado en el entorno local.

Estos resultados pertenecen al ZIP base, no certifican los cambios Flutter recientes de la rama. Las pruebas del outbox policial continúan pendientes de ejecución real con Flutter.

## Estado

CI de GitHub Actions: **BLOQUEADO POR ASIGNACIÓN DE RUNNERS**.  
Código backend/SQLite del ZIP base: **verificado localmente**.  
Flutter/Android/iOS de la rama: **pendiente de runner y toolchain**.

## Actualización de seguimiento — ejecución #153

**Fecha de observación:** 20/12/2026.

Se consultó la ejecución #153 del workflow **S.O.S.PY verification** (run ID `50693967545`) asociada al último commit conciliado. Los cuatro jobs terminaron en `failure`:

- `police-ios-no-codesign-build`
- `flutter-static-validation`
- `backend-and-database`
- `police-android-debug-build`

La API de jobs devolvió `steps=null` y `logs_url=null` para los cuatro. Por tanto, esta ejecución tampoco aporta evidencia de que checkout, instalación, análisis o compilación hayan comenzado. Se mantiene el diagnóstico como **bloqueo previo a los pasos del workflow / asignación de runner no confirmada**, no como fallo de código ni como CI aprobado.

### Evidencia consultada

- Workflow run: https://github.com/Ferreira1823/S.O.S.-PY-FINAL/actions/runs/50693967545
- Jobs: https://api.github.com/repos/Ferreira1823/S.O.S.-PY-FINAL/actions/runs/50693967545/jobs

### Decisión

No cambiar los scripts de build ni retirar jobs de plataforma por esta evidencia. Mantener pendientes las validaciones Flutter/Android/iOS y reexaminar los logs y pasos cuando GitHub asigne runners. La causa de la falta de asignación sigue sin estar determinada; revisar políticas de Actions, minutos y límite de gasto desde la configuración del propietario.
