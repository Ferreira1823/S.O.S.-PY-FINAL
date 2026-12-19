# S.O.S PY FINAL — JORGE FERREIRA
## Informe de avance técnico — Componente 2: aplicación ciudadana Flutter

**Fecha:** 19-12-2026  
**Componente:** aplicación ciudadana Android/iOS basada en Flutter.  
**Estado:** mejoras funcionales, privacidad y seguridad aplicadas en la copia de trabajo. La entrega del componente todavía no se considera final: falta resolver dependencias, ejecutar Flutter analyze/tests/build y validar en dispositivos físicos.

## 1. Funcionalidades de base identificadas

- Registro e inicio de sesión con Firebase Authentication.
- Perfil ciudadano, contactos de confianza e historial.
- Activación SOS manual y por activadores auxiliares configurados.
- Cola local de mensajes críticos con reintento y confirmación del servidor.
- Envío inicial del SOS antes de esperar GPS y geocodificación.
- Actualizaciones de ubicación durante una emergencia activa.
- Captura de audio/video opcional elegida antes de la emergencia.
- Almacenamiento local de evidencia y consentimiento separado para cada subida.
- Notificaciones push a contactos con cuenta, mediante el flujo Firebase existente.
- Confirmación ciudadana para aceptar una solicitud remota de cierre.

## 2. Cambios de producto y marca

1. Unificación de la identidad visible como **S.O.S PY FINAL — JORGE FERREIRA** en splash, onboarding, login, acerca de, encabezado y menú lateral.
2. Nombre visible de Android/iOS actualizado; se preservaron package IDs y canales nativos que requieren una migración coordinada con Firebase.
3. Se eliminó el perfil de demostración con datos personales de Francisco Escobar y valores de cédula/teléfono de ejemplo; los campos quedan vacíos hasta que el ciudadano los complete.
4. Se reemplazaron los interruptores ficticios de Configuración por accesos a pantallas y ajustes que sí tienen implementación.
5. Se retiró un botón de borrado total que no ejecutaba ninguna acción.
6. Se aclaró que el cierre de sesión no está permitido mientras exista una emergencia SOS activa.
7. Se actualizó la guía de la app y la hoja de ruta según las decisiones vigentes de privacidad y funcionamiento.

## 3. Seguridad y privacidad implementadas

1. **Credenciales biométricas:** se eliminó el flujo que guardaba CI y contraseña Firebase en SharedPreferences para simular login por huella. En el arranque se purgan los valores históricos `biometric_ci` y `biometric_pass`. Firebase mantiene su propia sesión; la biometría queda reservada a acciones locales protegidas.
2. **Almacenamiento cifrado:** se añadió `flutter_secure_storage` y migración de PIN, perfil ciudadano y contactos desde SharedPreferences al almacén seguro del sistema operativo. Al cerrar sesión se eliminan perfil y contactos locales.
3. **PIN de desactivación:** se retiró el PIN predeterminado para instalaciones nuevas. Se exige PIN nuevo de seis dígitos y se guarda en almacenamiento seguro. Si no hay PIN o el anterior es débil/antiguo, el diálogo dirige al flujo de configuración/actualización. Los PIN heredados se migran para permitir actualización; se recomienda reemplazar especialmente el histórico `1234`.
4. **Datos médicos:** el consentimiento médico queda desactivado por defecto. Los perfiles antiguos sin constancia de consentimiento se migran a `shareMedical=false`. Un expediente de emergencia solo incluye datos médicos cuando hay activación explícita y marca temporal de consentimiento.
5. **Minimización del expediente:** se creó `EmergencyProfilePolicy`, que limita el perfil de emergencia a UID, nombre y teléfono; excluye cédula, correo e imagen. Sangre, alergias y otros datos médicos solo se incorporan con consentimiento verificable.
6. **Consulta de cédula:** antes de enviar la CI a tuRUC se solicita autorización. La app advierte que el nombre recibido es una sugerencia externa, no una verificación oficial de identidad.
7. **Geolocalización:** se retiró la llamada HTTP directa a Nominatim que transmitía coordenadas exactas a un servicio externo. Se conserva el intento de geocodificación nativa del dispositivo.
8. **Endpoint de monitoreo:** se eliminó la URL Render heredada como destino predeterminado. No se enviarán alertas a un servidor externo no confirmado; sin URL configurada, los mensajes críticos permanecen en cola local.
9. **Transporte:** se exige HTTPS para servidores remotos. HTTP se permite solo en direcciones locales de desarrollo (localhost, emulador y rangos privados).
10. **Autenticación de enlace:** se retiró el campo de token manual, que no participaba del flujo real. El canal móvil utiliza Firebase ID tokens.
11. **Cierre de emergencia:** las solicitudes remotas ahora exigen coincidencia exacta del ID de emergencia; se eliminó la comparación parcial que podía asociar una solicitud con otro expediente.
12. **Cierre sin red:** el evento de finalización se encola como mensaje crítico. Un fallo de Firestore o del widget no debe impedir el cierre local ni dejar bloqueado el seguimiento.
13. **Consentimiento médico y datos de perfil:** se agregó una explicación visible de qué datos básicos se comparten al activar SOS y que los datos médicos son opcionales.
14. **Notificaciones:** se retiraron logs que imprimían teléfonos de contactos.

## 4. Pruebas y validaciones

- `pubspec.yaml`: YAML válido.
- Workflow GitHub Actions: YAML válido.
- `firebase.json` y `google-services.json` Android: JSON válido.
- `AndroidManifest.xml`: XML válido.
- Comprobaciones estáticas de política: PASS para migración a secure storage, retirada de contraseñas biométricas, eliminación del endpoint heredado, HTTPS remoto, retiro de Nominatim directo, consentimiento tuRUC, ausencia de switches ficticios y bloqueo de logout durante SOS activo.
- Se añadieron pruebas Flutter para política de URL de servidor y minimización/consentimiento de datos médicos.
- **Flutter analyze, flutter test y APK build: NO EJECUTADOS.** No hay Flutter ni Dart SDK instalados en el entorno de trabajo. Tampoco existe `.dart_tool`; por tanto, no se declara compilación ni pruebas Dart aprobadas.
- Se añadió `.github/workflows/sospy-mobile-ci.yml` para ejecutar `flutter pub get`, `flutter analyze`, `flutter test` y `flutter build apk --debug` al integrar el código en GitHub.

## 5. Archivos y configuración Firebase

- Se conservó `android/app/google-services.json`, necesario para el cliente Android de Firebase.
- Se eliminó una segunda copia idéntica de `google-services.json` ubicada en la raíz de la app.
- No se encontraron archivos de cuenta de servicio Firebase Admin, claves PEM, keystores, archivos `.env` ni bases de datos operativas en el paquete ciudadano.
- El proyecto Firebase conserva el ID técnico heredado `emergency-response-syste-55da1` y el package ID Android `com.example.panic_button_flutter`. No se cambiaron porque deben coordinarse con Firebase Console, los bundle IDs iOS y los clientes registrados antes de una migración.

## 6. Pendientes que impiden declarar terminado el componente

1. Ejecutar `flutter pub get` y regenerar `pubspec.lock` con la nueva dependencia `flutter_secure_storage`.
2. Ejecutar `flutter analyze`, `flutter test` y resolver todos los errores y warnings relevantes.
3. Compilar APK debug y release de prueba; revisar firma y package ID institucional definitivo.
4. Probar en Android físico: permisos de ubicación, segundo plano, GPS, widgets, FCM, reinicio del proceso, pantalla bloqueada y fabricantes con restricciones agresivas de batería.
5. Probar cámara/micrófono, captura interrumpida, archivos locales y consentimiento de subida en escenarios reales controlados.
6. Cifrar también la cola crítica y metadatos de evidencia que todavía permanecen en SharedPreferences.
7. Forzar la actualización de PIN histórico débil `1234` para todos los usuarios existentes.
8. Revisar reglas Firestore, Cloud Functions, App Check, autorización por UID, retención y borrado de datos.
9. Completar pruebas end-to-end con el Dashboard de pruebas y la app policial.
10. Definir la URL HTTPS oficial del servidor y el proyecto Firebase institucional antes de enviar alertas fuera del entorno local.

## 7. Conclusión

La aplicación ciudadana recibió mejoras importantes de seguridad, privacidad, conectividad y coherencia funcional. Se eliminaron credenciales biométricas almacenadas en texto plano, se migraron datos sensibles a almacenamiento seguro, se limitó la divulgación de información médica y se evitó enviar alertas a un endpoint heredado no confirmado. También se mejoró el cierre offline y se eliminaron controles de interfaz ficticios.

**No se declara el componente terminado ni apto para emergencias reales.** La compilación Flutter, pruebas en dispositivos físicos, reglas Firebase y validación institucional siguen pendientes. La siguiente etapa es conseguir una ejecución limpia de CI y corregir los problemas que revele.
