# S.O.S.PY Policía — integración Flutter

Aplicación Flutter independiente para agentes y móviles policiales.

## Alcance funcional del código fuente

- Inicio de sesión institucional mediante Firebase Authentication.
- Asociación de la sesión con una unidad policial administrada por backend.
- Consulta y actualización de asignaciones.
- Estados operativos: asignada, en camino y en el lugar.
- Ubicación GPS con precisión y fecha de captura.
- Cola local de acciones para reintentar operaciones cuando vuelve la conectividad.
- Canal Socket.IO con respaldo por consulta periódica.
- Registro de token de notificaciones push.
- Apertura de navegación externa hacia la ubicación del incidente.

## Estado de plataforma

El paquete de fuentes contiene Dart y pubspec, pero no contiene todavía los directorios nativos completos `android/` e `ios/`. El scaffold debe generarse con Flutter SDK en un entorno controlado y revisarse antes de distribuir.

Ejecutar desde la raíz del repositorio:

```bash
bash scripts/bootstrap-police-platforms.sh
cd mobile/police_response_app
flutter pub get
flutter analyze
flutter test
```

El script de scaffold debe revisarse junto con la versión efectiva de `flutter_background_service`; la presencia de permisos/manifiestos no demuestra que el servicio funcione en segundo plano.

## Configuración obligatoria por ambiente

- Configurar un proyecto Firebase institucional propio.
- Proveer configuración cliente Android/iOS por ambiente fuera del repositorio.
- Configurar FCM y APNs; probar entrega real en dispositivos.
- Configurar URL HTTPS del backend y credenciales de prueba.
- Definir package ID y bundle ID institucionales.
- Firmar builds sólo con certificados custodiados por el titular.

No subir claves privadas, archivos de servicio, contraseñas, certificados, keystores ni datos personales al repositorio.

## Restricciones conocidas

- El seguimiento en segundo plano está implementado sólo para Android en el código actual.
- La configuración de iOS no demuestra seguimiento continuo; requiere implementación y validación específica con Core Location y políticas de Apple.
- La app no debe usarse para despachar emergencias reales hasta completar pruebas integrales, seguridad independiente y autorización institucional.
