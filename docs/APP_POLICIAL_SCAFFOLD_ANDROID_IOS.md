# App policial — scaffold Android/iOS

El código Flutter de la app policial está en `mobile/police_response_app/lib`. El directorio aún no tiene plataformas nativas completas.

Se preparó `scripts/bootstrap-police-platforms.sh` en el paquete de trabajo para generar scaffolds Android e iOS limpios con Flutter, sin sobrescribir código existente.

## Android
- Permisos previstos: red, ubicación precisa/aproximada y background, servicio foreground de ubicación, notificaciones y wake lock.
- Servicio foreground del plugin `flutter_background_service`.
- Copias de seguridad Android deshabilitadas por defecto.
- Seguimiento sujeto a permisos del agente, notificación visible y pruebas reales.

## iOS
- Se deben configurar textos de uso de ubicación, capacidades background `location` y `remote-notification`, APNs y autorización Always.
- No se promete seguimiento continuo equivalente a Android: requiere implementación y validación específica con `CLLocationManager`.
- No se habilita cámara ni micrófono en la app policial.

## Pendiente para compilar
Registrar IDs institucionales, generar Firebase por ambiente sin versionar archivos de configuración, configurar APNs/FCM y firma. Ejecutar `flutter pub get`, `flutter analyze`, pruebas, build APK y build iOS en macOS.

Generar scaffolds no equivale a compilar, firmar, certificar ni autorizar uso operativo.