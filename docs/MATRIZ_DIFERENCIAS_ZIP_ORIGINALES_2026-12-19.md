# Matriz de diferencias entre ZIP originales y copia integrada

Fecha: 2026-12-19. Esta matriz es una comparación de archivos, no una certificación funcional.

## Dashboard (emergency-dashboard-master)

Comparación excluyendo directorios generados: 119 archivos originales; 198 en copia integrada; 101 idénticos; 17 modificados; 1 omitido; 80 añadidos.

### Modificados
- `.gitignore`
- `database.js`
- `package-lock.json`
- `package.json`
- `server.js`
- `src/App.tsx`
- `src/components/AnalyticsDashboard.tsx`
- `src/components/AuditLogs.tsx`
- `src/components/EmergencyDetailsModal.tsx`
- `src/components/EmergencyMap.tsx`
- `src/components/LiveEmergencyDisplay.tsx`
- `src/components/Login.tsx`
- `src/components/Sidebar.tsx`
- `src/components/UserManagement.tsx`
- `src/contexts/UserContext.tsx`
- `src/services/WebSocketService.ts`
- `src/types/User.ts`

### Omitido deliberadamente
- `emergencies.db`: base de datos local de desarrollo; no debe distribuirse ni versionarse como fuente.

### Añadidos
- Políticas/módulos backend: `ai_assistant_policy.js`, `ai_audio_policy.js`, `ai_context_policy.js`, `ai_source_freshness.js`, `api_route_auth.js`, `authz.js`, `evidence_backup.js`, `evidence_preview_token.js`, `evidence_stream_upload.js`, `evidence_upload_policy.js`, `health_policy.js`, `location_quality.js`, `mobile_auth.js`, `mobile_message_queue.js`, `police_realtime_policy.js`, `police_unit_recommendations.js`, `police_workflow.js`, `rate_limit.js`.
- UI: `src/components/BackupManager.tsx`, `src/components/SospyAIAssistant.tsx`.
- Pruebas automatizadas: archivos `tests/*` de políticas IA, autorización, evidencia, salud, ubicación, móvil, policía, límites, migraciones e integridad SQLite.
- Documentación: pasos 7–37 de Fase 6 (sin README de paso 29 en el paquete revisado).
- Ejemplo de entorno: `server/ENVIRONMENT.example`.

## Aplicación ciudadana (panic_button_flutter-master)

Comparación excluyendo directorios generados: 207 archivos originales; 212 en copia integrada; 185 idénticos; 22 modificados; 3 omitidos; 5 añadidos.

### Modificados
- `android/app/src/main/AndroidManifest.xml`
- `android/app/src/main/kotlin/com/example/panic_button_flutter/EmergencyAccessibilityService.kt`
- `android/app/src/main/kotlin/com/example/panic_button_flutter/MainActivity.kt`
- `android/app/src/main/kotlin/com/example/panic_button_flutter/PanicWidgetProvider.kt`
- `android/app/src/main/res/xml/accessibility_service_config.xml`
- `ios/Runner/Info.plist`
- `lib/main.dart`
- `lib/screens/contacts_screen.dart`
- `lib/screens/emergency_active_screen.dart`
- `lib/screens/onboarding_screen.dart`
- `lib/screens/panic_home_screen.dart`
- `lib/screens/permission_settings_screen.dart`
- `lib/screens/profile_screen.dart`
- `lib/screens/settings_screen.dart`
- `lib/services/auth_service.dart`
- `lib/services/background_service.dart`
- `lib/services/connectivity_service.dart`
- `lib/services/emergency_notification_service.dart`
- `lib/services/home_controller.dart`
- `lib/services/permission_service.dart`
- `lib/services/storage_service.dart`
- `pubspec.yaml`

### Omitidos deliberadamente de la copia segura
- `android/app/google-services.json`
- `google-services.json`
- `lib/firebase_options.dart`

Son configuración Firebase de ambiente. Deben regenerarse/proporcionarse para el proyecto Firebase institucional y manejarse según la política privada del titular. Su ausencia impide afirmar que Firebase está listo en runtime.

### Añadidos
- `android/app/src/main/kotlin/com/example/panic_button_flutter/PanicWidgetActionReceiver.kt`
- `android/app/src/main/res/xml/data_extraction_rules.xml`
- `lib/screens/evidence_settings_screen.dart`
- `lib/services/evidence_capture_service.dart`
- `lib/services/evidence_upload_service.dart`

## App policial

La carpeta `mobile/police_response_app` es un componente añadido a la copia integrada. Contiene `lib/main.dart`, `lib/police_background_tracking.dart`, `lib/police_outbox.dart`, `pubspec.yaml`, README y fragmentos de configuración Android. No contiene aún scaffolds nativos Android/iOS completos ni un proyecto listo para compilar. El script `scripts/bootstrap-police-platforms.sh` requiere Flutter SDK, que no estaba instalado en el entorno de auditoría.

## Interpretación y pendientes

1. La omisión de la base SQLite y de los tres archivos Firebase fue deliberada por saneamiento; no significa que se deban ignorar al configurar un entorno real.
2. Los 17 archivos de dashboard y 22 de la app ciudadana cambiaron de contenido. Los nombres están identificados, pero la revisión semántica exhaustiva de cada diff aún debe completarse antes de certificar que no hay regresiones.
3. Los 80 archivos añadidos al dashboard deben vincularse requisito por requisito con pruebas y endpoints; la existencia de un archivo no demuestra que una función esté operativa.
4. El paquete contiene referencias a los pasos 7–28 y 30–37; el paso 29 no aparece numerado. Debe aclararse contra el historial de trabajo antes de considerarlo faltante o intencionalmente omitido.
5. La rama GitHub de integración contiene documentación y scripts de preparación, pero no se ha publicado todavía el árbol completo de los dos proyectos fuente ni la app policial completa.
