# S.O.S PY FINAL — JORGE FERREIRA
## Informe de avance técnico — Componente 5: servicios de apoyo, IA e integraciones institucionales

**Fecha:** 19-12-2026  
**Alcance:** directorio ciudadano de servicios oficiales, estado de conectores institucionales del Dashboard y límites de seguridad de S.O.S PY FINAL AI.  
**Estado:** directorio y panel de estado incorporados a la copia de trabajo. No existen todavía conexiones oficiales con la central 911, CCTV, CONATEL ni APIs de los ministerios.

## 1. Directorio ciudadano incorporado

Se agregó **Servicios de apoyo** al menú de la app ciudadana. El ciudadano puede abrir el marcador telefónico o los sitios/canales oficiales:

| Servicio | Canal | Uso |
|---|---:|---|
| Policía Nacional | 911 | Peligro inmediato y respuesta policial urgente. |
| Bomberos Voluntarios | 132 | Incendios, rescates y emergencias atendidas por bomberos. |
| SEME | 141 | Emergencias médicas extrahospitalarias. |
| SOS Mujer · Ministerio de la Mujer | 137 | Atención nacional, gratuita y 24 horas para mujeres en situación de violencia. |
| WhatsApp SOS Mujer | 0961 137 137 | Canal escrito oficial de atención, 24 horas. |
| Fono Ayuda · MINNA | 147 | Orientación gratuita 24 horas ante vulneraciones de derechos de niñas, niños y adolescentes. |

Para Fono Ayuda, la información oficial indica que se marca 147 desde línea fija o redes Tigo, Vox y Personal; en Personal sin saldo puede aplicarse un límite de tres minutos. La app informa esta condición.

La pantalla aclara que tocar llamar/WhatsApp abre una aplicación externa y que el ciudadano decide qué comunicar. No se envían automáticamente el perfil, la ubicación ni las evidencias a esos servicios. También aclara que el SOS de S.O.S PY FINAL llega al backend propio y que la conexión directa con la central oficial 911 todavía no está integrada.

## 2. Panel de integraciones institucionales del Dashboard

Se incorporó una página protegida **Integraciones institucionales**, visible para los roles supervisor y operador, además del administrador. La consulta se registra en auditoría y no expone URLs privadas, claves ni tokens.

Estados que informa:

- **Panel central S.O.S PY FINAL:** módulo interno.
- **Central oficial 911/despacho institucional:** no conectado; requiere convenio, API oficial y pruebas de interoperabilidad.
- **Móviles policiales y GPS:** módulo interno; falta completar Firebase institucional y pruebas físicas.
- **Evidencias ciudadanas:** módulo interno de carga autenticada y vista previa autorizada; faltan retención y cadena de custodia institucional.
- **Proveedor de IA:** solo indica si existen `OPENAI_API_KEY` y `OPENAI_MODEL`; aun detectadas, las credenciales no prueban conectividad ni disponibilidad.
- **CCTV de Policía Nacional:** no conectado por defecto. Si existen variables de gateway, se marca configuración detectada pero no verificada; no se abren streams ni se consultan cámaras.
- **Ministerio de la Mujer y MINNA:** directorio público; no hay envío automático de expedientes ni integración de bases de datos.
- **CONATEL / zero-rating:** requiere convenio y aprobación; no se declara habilitado.

La página distingue explícitamente un módulo interno de una integración externa real. No realiza llamadas de prueba a cámaras, ministerios, 911 ni CONATEL.

## 3. Límites y seguridad de S.O.S PY FINAL AI

- El asistente usa exclusivamente contexto operacional permitido de emergencias, unidades, asignaciones y metadatos de evidencias.
- No puede consultar registros policiales externos, personas, matrículas, órdenes de captura, biometría ni identificar por rostro o voz.
- Se ampliaron las reglas para bloquear solicitudes de acceso a CCTV, streams de cámaras y micrófonos de teléfonos ciudadanos.
- Las instrucciones del modelo prohíben afirmar acceso a CCTV, streams en vivo, micrófonos de ciudadanos o bases institucionales externas.
- El micrófono del operador solo se activa cuando el propio funcionario inicia una grabación de voz. El audio se envía para transcripción; no se almacena como archivo en S.O.S PY FINAL. El proveedor se invoca con `store: false`.
- La IA no decide despachos, detenciones, asignaciones ni cierres; las recomendaciones requieren revisión humana y referencias a fuentes.
- La IA necesita `OPENAI_API_KEY` y `OPENAI_MODEL`; si faltan, la consulta no se envía a un proveedor.

## 4. Pruebas y verificaciones

- Suite backend: 21/21 pruebas Node PASS.
- Suite SQLite: 10/10 pruebas PASS.
- `institutional_integrations.test.js`: PASS para estados internos, directorios, CCTV no conectado, CONATEL pendiente, detección de configuración y ausencia de secretos en la respuesta.
- `authz.test.js`: PASS; supervisor y operador pueden consultar integraciones, viewer no.
- `route_auth_matrix.test.js`: PASS; endpoint protegido por autenticación y permiso `integrations.view`.
- `ai_assistant_policy.test.js`: PASS; bloquea consultas sobre cámaras CCTV y micrófonos de teléfonos ciudadanos.
- YAML de apps y workflow: PASS.
- XML de manifiestos Android: PASS.
- Comprobaciones estáticas del directorio ciudadano, navegación externa, panel de integraciones, permisos y auditoría: PASS.
- **TypeScript build: NO EJECUTADO**, dependencias npm no instaladas.
- **Flutter analyze/test/APK: NO EJECUTADOS**, Flutter/Dart no están instalados.

## 5. Fuentes oficiales del directorio

- [Portal Paraguay — teléfonos de emergencia](https://www.paraguay.gov.py/estado/poder-ejecutivo/interior): publica 911, 132, 141, 137 y 147.
- [Ministerio de la Mujer — SOS Mujer 137](https://mujer.gov.py/sos-mujer/): cobertura nacional, gratuita y 24 horas, coordinada con Policía Nacional y otras instituciones.
- [Ministerio de la Mujer — nueva línea WhatsApp 0961 137 137](https://mujer.gov.py/ministerio-de-la-mujer-incorpora-nueva-linea-de-whatsapp-para-fortalecer-la-atencion-a-mujeres-en-situacion-de-violencia/).
- [MINNA — Fono Ayuda 147](https://minna.gov.py/fonoayuda/): orientación gratuita y atención 24 horas, con las condiciones de acceso por operadora descritas en la página.
- [Cuerpo de Bomberos Voluntarios del Paraguay — línea 132](https://www.bomberoscbvp.org.py/132-central-de-comunicaciones-y-alarmas/): central de comunicaciones y alarmas, con servicio permanente.

Los contactos se deben revisar periódicamente; la app abre los canales oficiales y no promete que un organismo haya recibido un expediente S.O.S PY.

## 6. Pendientes para completar el componente

1. Convenio y API oficial para interconectar el panel con la central 911 y validar recepción, acuse, estado y trazabilidad.
2. Acuerdo con Policía Nacional y proveedor/gateway CCTV; definir cámaras autorizadas, roles, zonas, auditoría, tokens temporales y límites de consulta. No habilitar reconocimiento facial ni vigilancia biométrica.
3. Convenios y protocolos de derivación con Ministerio de la Mujer y MINNA, con consentimiento, minimización de datos y protección reforzada de menores.
4. Acuerdo con CONATEL y operadoras para zero-rating, con pruebas técnicas por red y sin prometer acceso sin saldo antes de su aprobación.
5. Configurar y probar proveedor/modelo de IA en un entorno institucional controlado.
6. Ejecutar build TypeScript, Flutter y pruebas end-to-end en infraestructura y dispositivos autorizados.

## 7. Conclusión

S.O.S PY FINAL ya incorpora un directorio ciudadano de servicios oficiales y un panel interno que muestra con transparencia qué módulos existen, qué conectores no están conectados y qué autorizaciones faltan. La IA tiene límites explícitos sobre privacidad, CCTV, micrófonos y decisiones operativas.

**No se declara integrado con la central oficial 911, cámaras policiales, bases ministeriales ni CONATEL.** Esas conexiones requieren acuerdos, APIs, credenciales institucionales, pruebas y aprobación formal. El componente queda en avance funcional y de arquitectura, no en producción.