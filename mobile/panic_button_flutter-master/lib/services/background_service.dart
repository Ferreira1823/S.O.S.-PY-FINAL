import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:geolocator/geolocator.dart';
import 'package:home_widget/home_widget.dart';

import 'connectivity_service.dart';
import 'emergency_repository.dart';
import 'location_service.dart';
import 'notification_service.dart';
import 'shake_detector_service.dart';
import 'storage_service.dart';

bool _panicActivationInProgress = false;

class BackgroundService {
  static const String notificationChannelId = 'emergency_monitoring_v2';
  static const int notificationId = 890;

  Future<void> initialize() async {
    final service = FlutterBackgroundService();
    const channel = AndroidNotificationChannel(
      notificationChannelId,
      'Rastreo de Emergencia Activo',
      description: 'Mantiene el servicio de monitoreo durante una emergencia.',
      importance: Importance.high,
    );
    final localNotifications = FlutterLocalNotificationsPlugin();
    await localNotifications
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);

    await service.configure(
      androidConfiguration: AndroidConfiguration(
        onStart: onStart,
        autoStart: false,
        isForegroundMode: true,
        notificationChannelId: notificationChannelId,
        initialNotificationTitle: 'PROTECCIÓN ACTIVA',
        initialNotificationContent: 'Monitoreo de emergencia disponible',
        foregroundServiceNotificationId: notificationId,
      ),
      iosConfiguration: IosConfiguration(
        autoStart: false,
        onForeground: onStart,
        onBackground: onIosBackground,
      ),
    );
  }
}

@pragma('vm:entry-point')
Future<bool> onIosBackground(ServiceInstance service) async {
  WidgetsFlutterBinding.ensureInitialized();
  DartPluginRegistrant.ensureInitialized();
  return true;
}

@pragma('vm:entry-point')
void onStart(ServiceInstance service) {
  WidgetsFlutterBinding.ensureInitialized();
  DartPluginRegistrant.ensureInitialized();
  unawaited(_initializeBackgroundWork(service));
  service.on('stopService').listen((_) => service.stopSelf());
}

Future<void> _initializeBackgroundWork(ServiceInstance service) async {
  final storage = StorageService();
  try {
    await storage.init();
    var firebaseReady = Firebase.apps.isNotEmpty;
    if (!firebaseReady) {
      try {
        await Firebase.initializeApp();
        firebaseReady = Firebase.apps.isNotEmpty;
      } catch (error) {
        debugPrint('Firebase no configurado en isolate background: $error');
      }
    }

    final connectivity = ConnectivityService();
    if (firebaseReady) {
      try {
        connectivity.connect();
      } catch (error) {
        debugPrint('Conectividad autenticada no disponible: $error');
      }
    }
    final notifications = NotificationService();
    await notifications.init(requestPermission: false);
    final repository = EmergencyRepository();

    ShakeDetectorService().start(() async {
      await storage.reload();
      final now = DateTime.now().millisecondsSinceEpoch;
      if (now - storage.lastShakeTrigger < 5000) return;
      await storage.setLastShakeTrigger(now);
      if (storage.isSimulationMode) {
        await notifications.showNotification(
          id: 777,
          title: 'Simulación',
          body: 'Se detectó el movimiento de prueba.',
        );
        return;
      }
      final activeId = storage.activeEmergencyId;
      if (activeId == null) {
        await _activateBackgroundEmergency(
          service, storage, connectivity, notifications, repository,
          trigger: 'background_shake',
        );
      } else {
        connectivity.emit('mobile_reinforcements_request', {
          'emergencyId': activeId,
          'message': 'REFUERZO SOLICITADO POR SACUDIDA',
          'trigger': 'shake',
          'timestamp': DateTime.now().toIso8601String(),
        });
      }
    });

    connectivity.statusStream.listen((data) async {
      final activeId = storage.activeEmergencyId;
      final incomingId = (data['emergencyId'] ?? data['emergency']?['id'])?.toString();
      if (incomingId != null && incomingId == activeId) {
        final status = (data['status'] ?? data['emergency']?['status'])?.toString() ?? 'ACTUALIZACIÓN';
        await notifications.showNotification(
          id: 999,
          title: 'ESTADO DE EMERGENCIA: ${status.toUpperCase()}',
          body: data['message']?.toString() ?? 'Actualización del centro de control',
        );
        if (service is AndroidServiceInstance) {
          service.setForegroundNotificationInfo(
            title: 'RASTREO ACTIVO [${status.toUpperCase()}]',
            content: data['message']?.toString() ?? 'Actualización recibida',
          );
        }
      }
      if (incomingId != null && data['status'] != null) {
        await repository.addEmergencyLog(
          emergencyId: incomingId,
          status: data['status'].toString(),
          message: data['message']?.toString() ?? 'Actualización del centro de control',
          source: 'control_center_bg',
          type: data['type']?.toString(),
        );
      }
    });

    _setupBackgroundLocationStream(storage, connectivity);

    service.on('internal_physical_trigger').listen((event) async {
      await storage.reload();
      final trigger = event?['trigger']?.toString() ?? 'physical_button';
      if (storage.isSimulationMode) {
        await notifications.showNotification(
          id: 777,
          title: 'Simulación',
          body: 'Se detectó el gatillo físico de prueba.',
        );
        return;
      }
      final activeId = storage.activeEmergencyId;
      if (activeId == null) {
        await _activateBackgroundEmergency(
          service, storage, connectivity, notifications, repository,
          trigger: trigger,
        );
      } else {
        connectivity.emit('mobile_reinforcements_request', {
          'emergencyId': activeId,
          'message': 'REFUERZO SOLICITADO POR BOTÓN FÍSICO',
          'trigger': trigger,
          'timestamp': DateTime.now().toIso8601String(),
        });
      }
    });

    if (storage.activeEmergencyId == null && service is AndroidServiceInstance) {
      service.setForegroundNotificationInfo(
        title: 'PROTECCIÓN ACTIVA',
        content: 'Monitoreo de emergencia disponible',
      );
    }
  } catch (error, stackTrace) {
    debugPrint('Error inicializando isolate de emergencia: $error\n$stackTrace');
  }
}

void _setupBackgroundLocationStream(
  StorageService storage,
  ConnectivityService connectivity,
) {
  final LocationSettings settings = Platform.isAndroid
      ? AndroidSettings(
          accuracy: LocationAccuracy.bestForNavigation,
          distanceFilter: 5,
          intervalDuration: const Duration(seconds: 3),
        )
      : AppleSettings(
          accuracy: LocationAccuracy.bestForNavigation,
          distanceFilter: 5,
          allowBackgroundLocationUpdates: true,
          showBackgroundLocationIndicator: true,
        );
  Geolocator.getPositionStream(locationSettings: settings).listen(
    (position) async {
      final emergencyId = storage.activeEmergencyId;
      if (emergencyId == null) return;
      await connectivity.emitReliable('location_update', {
        'emergencyId': emergencyId,
        'location': {
          'latitude': position.latitude,
          'longitude': position.longitude,
          'accuracy': position.accuracy,
          'source': 'gps',
          'capturedAt': position.timestamp.toUtc().toIso8601String(),
        },
      });
    },
    onError: (error) => debugPrint('Error stream ubicación background: $error'),
  );
}

Future<void> _activateBackgroundEmergency(
  ServiceInstance service,
  StorageService storage,
  ConnectivityService connectivity,
  NotificationService notifications,
  EmergencyRepository repository, {
  required String trigger,
}) async {
  if (_panicActivationInProgress) return;
  _panicActivationInProgress = true;
  try {
    await storage.reload();
    if (storage.activeEmergencyId != null) return;

    Map<String, dynamic> profile = {};
    List<dynamic> contacts = [];
    try {
      final raw = storage.userProfile;
      if (raw != null) profile = Map<String, dynamic>.from(jsonDecode(raw));
      final rawContacts = storage.contacts;
      if (rawContacts != null) contacts = List<dynamic>.from(jsonDecode(rawContacts));
    } catch (error) {
      debugPrint('No se pudo leer perfil/contactos locales: $error');
    }

    final emergencyId = 'EMG_${DateTime.now().microsecondsSinceEpoch}';
    await storage.setActiveEmergencyId(emergencyId);
    await storage.setEmergencyStartTime(DateTime.now().millisecondsSinceEpoch);
    try {
      await HomeWidget.updateWidget(name: 'PanicWidgetProvider');
    } catch (_) {}
    service.invoke('panic_activated', {'emergencyId': emergencyId});

    // Primero se registra y encola la alerta mínima; GPS y servicios secundarios no la bloquean.
    await connectivity.emitReliable('emergency_activated', {
      'emergencyId': emergencyId,
      'triggerType': trigger,
      'userProfile': {
        if (profile['uid'] != null) 'uid': profile['uid'],
        if (profile['fullName'] != null) 'fullName': profile['fullName'],
      },
      'contacts': <dynamic>[],
      'location': null,
      'locationStatus': 'pending',
      'timestamp': DateTime.now().toUtc().toIso8601String(),
    });

    Position? position;
    Map<String, String> address = {
      'street': 'Ubicación no disponible',
      'city': 'No identificada',
      'neighborhood': 'No identificado',
      'referencePoint': 'Se actualizará cuando el GPS esté disponible',
    };
    try {
      final location = LocationService();
      position = await location.determinePosition().timeout(const Duration(seconds: 8));
      try {
        address = await location.getEnrichedAddress(position).timeout(const Duration(seconds: 4));
      } catch (_) {}
    } catch (error) {
      debugPrint('SOS guardado sin GPS inicial: $error');
    }

    if (position != null) {
      await connectivity.emitReliable('location_update', {
        'emergencyId': emergencyId,
        'location': {
          'latitude': position.latitude,
          'longitude': position.longitude,
          'accuracy': position.accuracy,
          'source': 'gps',
          'capturedAt': position.timestamp.toUtc().toIso8601String(),
          'address': address,
        },
      });
      try {
        await repository.createEmergencyRecord(
          emergencyId: emergencyId,
          userProfile: profile,
          contacts: contacts,
          latitude: position.latitude,
          longitude: position.longitude,
          addressInfo: address,
          triggerType: trigger,
        );
      } catch (error) {
        debugPrint('Registro secundario Firestore pendiente: $error');
      }
    }

    if (service is AndroidServiceInstance) {
      service.setForegroundNotificationInfo(
        title: 'EMERGENCIA ACTIVADA',
        content: 'SOS registrado localmente; sincronización sujeta a conectividad.',
      );
    }
    await notifications.showNotification(
      id: 100,
      title: 'SOS REGISTRADO',
      body: 'La solicitud quedó registrada en el dispositivo. Verificá la conexión para confirmar recepción.',
    );
  } catch (error, stackTrace) {
    debugPrint('Error activando SOS en background: $error\n$stackTrace');
  } finally {
    _panicActivationInProgress = false;
  }
}
