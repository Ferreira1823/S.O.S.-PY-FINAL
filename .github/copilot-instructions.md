# S.O.S.PY — instrucciones para agentes de código

## Fuente de verdad
- Lee `PLAN.md` y `BLOQUEOS.md` antes de modificar código.
- Trabaja sobre la rama de integración indicada en la tarea; nunca cambies a `main`.
- Consulta el código y las pruebas existentes antes de proponer cambios. No supongas que un archivo, servicio, API o dependencia existe.
- Los ZIP históricos son material de referencia, no autoridad para sobrescribir correcciones de seguridad ya integradas.

## Protocolo de trabajo
1. Ejecuta una sola tarea atómica por iteración.
2. Inspecciona primero contratos, llamadas y pruebas actuales.
3. Implementa el cambio mínimo necesario y añade/ajusta pruebas.
4. Ejecuta las validaciones disponibles. Si falta Flutter/Dart SDK, Firebase config, secretos o un runner, declara la validación como pendiente; nunca inventes un resultado PASS.
5. Si aparece un bloqueo crítico o falta un dato de producto, documenta el motivo en `BLOQUEOS.md` y detente en vez de adivinar.
6. Actualiza `PLAN.md` con el resultado, archivos y siguiente tarea.
7. Resume riesgos, comandos ejecutados y resultados reales.

## Salvaguardas obligatorias
- No hagas merge de PR, no despliegues y no modifiques `main` sin autorización expresa.
- No elimines ni debilites autenticación, autorización, aislamiento por UID, consentimiento, auditoría, validación de tokens ni controles de reintento.
- No uses coordenadas ficticias, credenciales por defecto, PIN predeterminados ni datos personales reales en pruebas.
- No guardes secretos, claves privadas, tokens, contraseñas ni archivos Firebase sensibles en el repositorio.
- No agregues dependencias ni cambies versiones/minSdk sin comprobar compatibilidad y documentar la decisión.
- No copies módulos heredados completos sin conciliar sus dependencias y APIs con la rama actual.

## Estructura conocida
- App Flutter ciudadana: `mobile/panic_button_flutter-master/`.
- Dashboard/backend y políticas: `dashboard/emergency-dashboard-master/`.
- Plan y bloqueos: `PLAN.md`, `BLOQUEOS.md`.
- Pruebas y workflows deben localizarse en el árbol real antes de asumir sus rutas.

## Criterio de finalización
Una tarea solo se considera terminada cuando el cambio está publicado en la rama de trabajo, la lectura posterior confirma el contenido y las validaciones declaradas tienen evidencia. Distingue siempre entre validación estática, tests ejecutados y build real.
