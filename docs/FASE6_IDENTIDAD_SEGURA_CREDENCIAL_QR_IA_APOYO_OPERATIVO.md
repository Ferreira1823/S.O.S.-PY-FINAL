# S.O.S.PY FINAL — Fase 6: Identidad Segura, Credencial Digital e IA de Apoyo Operativo

**Fecha:** 19 de diciembre de 2026  
**Estado:** especificación funcional y arquitectura propuesta; no equivale a implementación ni habilitación institucional.  
**Repositorio:** Ferreira1823/S.O.S.-PY-FINAL

## 1. Objetivo

Definir una ampliación transversal para las aplicaciones ciudadana y policial y el panel central. Esta fase consolida los nuevos requisitos acordados: alta asistida por lectura de cédula, verificación de presencia (prueba de vida), consentimiento grabado, credencial digital con QR dinámico y capacidades de IA para apoyar operaciones policiales bajo autorización y supervisión humana.

Esta documentación no afirma que el sistema esté conectado a bases policiales, cámaras institucionales, 911, Ministerio del Interior o CONATEL.

## 2. Módulo Identidad Segura — aplicación ciudadana

### Flujo de alta
1. Captura guiada del frente de la cédula.
2. Captura guiada del dorso.
3. OCR para proponer los campos que efectivamente aparezcan en el documento (nombre, apellido, número y otros datos legibles).
4. Validación de calidad, consistencia y revisión por el ciudadano antes de confirmar.
5. Si un campo no se lee con confianza, se marca para corrección manual; nunca se inventa ni se completa por inferencia.
6. Verificación facial y prueba de vida mediante instrucciones variables (por ejemplo, girar la cabeza o realizar un gesto facial), con alternativa asistida accesible si la persona no puede completar el reto.
7. Resultado y trazabilidad de la verificación.

La comparación entre rostro y foto documental puede producir falsos positivos o falsos negativos. No debe ser el único medio de acreditar identidad y debe existir revisión/recuperación asistida.

### Datos y privacidad
- Cifrado en tránsito y en reposo, control de acceso por función, auditoría y minimización.
- Separar imágenes documentales, plantillas biométricas y datos de perfil.
- Definir base jurídica, finalidad, retención, eliminación y derechos del titular antes de operar con datos reales.
- No reutilizar los datos biométricos del registro para vigilancia general, rastreo permanente o búsquedas indiscriminadas.
- No habilitar identificación facial masiva ni identificación de voz en cámaras o micrófonos.

## 3. Consentimiento por Voz

Una vez extraídos y confirmados los datos, la app genera un texto personalizado. Ejemplo ilustrativo:

> Yo, [nombre y apellido], con cédula de identidad número [número], declaro que autorizo a S.O.S.PY a compartir mi ubicación en tiempo real con el centro de atención y las autoridades autorizadas cuando active una emergencia, durante el tiempo necesario para atenderla.

El ciudadano:
1. Lee el texto mostrado en pantalla.
2. Escucha o revisa el texto antes de grabar.
3. Graba voluntariamente su declaración.
4. Confirma que la transcripción corresponde a lo expresado.
5. Recibe constancia con fecha, hora, versión del texto y estado del consentimiento.

La autorización debe ser específica, informada, revocable y separada por finalidad. Ubicación, audio, video y envío de evidencias son permisos distintos. La grabación no reemplaza los permisos del sistema operativo ni una base jurídica válida. No se debe condicionar el acceso a emergencias a consentimientos opcionales no necesarios.

## 4. Sesión persistente en la app ciudadana

Requisito de producto: la app no cerrará la sesión por inactividad ni por reinicio normal del teléfono; el cierre voluntario lo inicia el usuario.

Diseño recomendado:
- Tokens de corta duración con renovación segura y revocación del lado servidor.
- Almacenamiento protegido por el sistema operativo.
- Recuperación de sesión tras reinicio.
- Bloqueo local opcional mediante PIN/biometría para mostrar datos sensibles, sin convertirlo en cierre de sesión.
- Revocación remota en caso de pérdida, robo, fraude o compromiso de cuenta.
- Si el servidor revoca la cuenta o detecta un riesgo grave, debe proteger los datos y explicar el estado; “sesión persistente” no significa sesión imposible de revocar.

## 5. Credencial digital y QR dinámico

La pantalla principal ciudadana puede mostrar una credencial digital con gesto horizontal para alternar frente y dorso. La representación debe identificarse claramente como credencial de S.O.S.PY, no como sustituto legal de la cédula oficial.

### Verificación agente-ciudadano
- El ciudadano elige “Presentar identidad”.
- El sistema presenta un QR firmado, dinámico, de corta vigencia y de un solo uso.
- La app policial escanea el QR y valida firma, vencimiento, nonce y estado de la credencial con el servicio autorizado.
- La respuesta devuelve únicamente los campos permitidos para ese agente y ese propósito.
- Se registra quién consultó, cuándo, motivo y campos entregados.

No se deben codificar datos personales directamente dentro de un QR estático. Capturas de pantalla deben expirar y no servir como credenciales reutilizables. Debe existir alternativa si el teléfono o la red no están disponibles.

### Antecedentes y órdenes judiciales
La verificación de identidad no otorga por sí sola acceso a antecedentes, órdenes de captura ni expedientes. Esos datos solo podrán consultarse mediante integración oficial habilitada, autorización institucional, finalidad legítima, permisos por rol y auditoría. La respuesta debe mostrar fuente, fecha de actualización y estado de vigencia. Si no hay integración oficial, se mostrará “no disponible/no conectado”, nunca se inferirá “sin antecedentes”.

## 6. Aplicación policial

La incorporación policial incluye:
- Alta o activación por administración institucional, no auto-registro libre.
- Verificación de identidad y credenciales laborales conforme a política de la institución.
- Credencial de agente y vinculación con unidad/dependencia.
- Escaneo de QR ciudadano y respuesta mínima autorizada.
- Registro de consultas y motivo operativo.
- Protección de sesión y revocación acorde a la política institucional; no se aplica automáticamente la regla de sesión persistente ciudadana.

## 7. IA de Apoyo Operativo y búsqueda asistida

La IA podrá ayudar a operadores y agentes a organizar información disponible en fuentes institucionales expresamente conectadas y autorizadas:
- Buscar en registros operativos permitidos.
- Correlacionar reportes, identificadores de casos y datos de ubicación legítimamente disponibles.
- Presentar posibles coincidencias con fuente, hora, nivel de confianza y limitaciones.
- Mostrar la última ubicación registrada por una fuente autorizada, no una ubicación inventada o inferida como actual.
- Sugerir próximos pasos y elevar alertas al operador.

### Límites obligatorios
- No convertir la fotografía, plantilla facial o voz de cada ciudadano registrado en una lista de vigilancia.
- No realizar identificación biométrica masiva o persistente en cámaras públicas.
- No concluir identidad ni recomendar detención únicamente por una coincidencia algorítmica.
- Una posible coincidencia requiere verificación humana y consulta oficial vigente antes de cualquier actuación.
- Separar los flujos de persona desaparecida, emergencia, persona de interés y orden de captura; cada uno tiene criterios y autorizaciones diferentes.
- Las cámaras y dispositivos móviles solo se utilizan cuando la institución ha habilitado legal y técnicamente la fuente y el propósito.
- No activar ni escuchar micrófonos de ciudadanos de forma encubierta.

## 8. Asistente de audio policial

El agente puede iniciar una función de audio en un dispositivo institucional autorizado, con indicador visible y reglas de retención. La IA puede transcribir o resumir comunicaciones autorizadas y detectar referencias operativas para revisión.

**No es fiable identificar a una persona por el mero sonido de su voz ni determinar que quien habla tiene una orden de captura.** Por tanto, el sistema no emitirá “la persona buscada está cerca” basándose solo en voz. Podrá mostrar una referencia verbal relevante para el caso, con contexto y fuente, sin atribuirla a un hablante identificado; el agente deberá verificar por canales oficiales.

## 9. Arquitectura lógica

```mermaid
flowchart TD
  A[App ciudadana] --> B[Servicio de identidad]
  A --> C[Consentimientos y evidencias]
  D[App policial] --> E[Servicio de credenciales y QR]
  E --> B
  E --> F[Autorización y auditoría]
  B --> F
  G[Panel 911 / operador S.O.S.PY] --> H[IA de apoyo operativo]
  H --> I[Fuentes institucionales autorizadas]
  I --> F
  H --> G
  F --> J[Registro de auditoría]
```

### Secuencia QR

```mermaid
sequenceDiagram
  participant C as App ciudadana
  participant S as Servicio S.O.S.PY
  participant P as App policial
  C->>S: Solicita QR de presentación
  S-->>C: Token firmado, temporal y de un solo uso
  P->>S: Escanea y valida token + credenciales del agente
  S->>S: Comprueba permisos, propósito y vigencia
  S-->>P: Datos mínimos autorizados o denegación
  S->>S: Registra consulta y resultado
```

## 10. Ilustración conceptual

La ilustración de esta fase debe entenderse como material visual de concepto, no como captura de una app construida ni prueba de integración. Cualquier nombre, cédula, rostro, ubicación o resultado que aparezca en una imagen ilustrativa debe ser ficticio y no representar una consulta real. En particular, nunca se debe mostrar “sin antecedentes” sin una respuesta oficial verificada.

## 11. Criterios de aceptación

- OCR propone campos y permite corregirlos; no inventa datos.
- El ciudadano confirma cada dato antes del alta.
- Prueba de vida incluye control de calidad, protección contra repetición y vía alternativa.
- Consentimiento por voz registra texto/versión, fecha, resultado y revocación.
- La sesión ciudadana sobrevive a reinicios y no caduca por inactividad, pero admite revocación segura.
- QR es firmado, dinámico, temporal, de un solo uso y no contiene PII en claro.
- App policial exige identidad institucional y permisos para consultar.
- Consultas sensibles quedan auditadas y minimizadas.
- IA devuelve fuente y fecha; no transforma coincidencias en certezas.
- Ninguna búsqueda biométrica o de audio se activa sin autorización, alcance, evaluación legal y revisión humana.
- Fallos de red o de fuente se presentan como “no disponible”, no como ausencia de antecedentes o coincidencias.

## 12. Estado y trabajo pendiente

**Estado actual de esta fase: especificación documentada.** No se afirma que estas funciones estén implementadas en los APK o backend existentes.

Trabajo técnico posterior:
1. Evaluación legal y de protección de datos en Paraguay.
2. Selección y prueba de OCR/document capture.
3. Selección de proveedor/SDK de prueba de vida con evaluación independiente.
4. Diseño de esquema de consentimiento y almacenamiento de evidencias.
5. Implementación de servicio de identidad, QR y auditoría.
6. Integración con la app ciudadana y la app policial.
7. Pruebas de seguridad, accesibilidad, falsos positivos y rendimiento.
8. Convenios y APIs oficiales para cualquier dato policial o cámara.
9. Pruebas piloto controladas y aprobación institucional antes de producción.

---
**Principio rector:** S.O.S.PY debe mejorar la protección y la respuesta a emergencias, respetando la dignidad, privacidad, legalidad y derechos de las personas.
