import 'dart:async';
import 'dart:convert';
import 'dart:ui' as ui;

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:geolocator/geolocator.dart';
import 'package:home_widget/home_widget.dart';
import 'package:vibration/vibration.dart';

import '../app_navigator.dart';
import '../theme.dart';
import 'connectivity_service.dart';
import 'emergency_notification_service.dart';
import 'emergency_repository.dart';
import 'evidence_capture_service.dart';
import 'location_service.dart';
import 'shake_detector_service.dart';
import 'storage_service.dart';

class HomeController {
  static final HomeController _instance = HomeController._internal();
  factory HomeController() => _instance;
  HomeController._internal();

  final _connectivity = ConnectivityService();
  final _storage = StorageService();
  final _locationService = LocationService();
  final _emergencyRepository = EmergencyRepository();

  bool isActivated = false;
  String? currentEmergencyId;
  VoidCallback? onStateChanged;
  Future<void> Function(String emergencyId)? onEmergencyStarted;
  StreamSubscription<Map<String, dynamic>>? _statusSubscription;
  StreamSubscription<Map<String, dynamic>>? _messageSubscription;
  StreamSubscription<Map<String, dynamic>?>? _backgroundSubscription;

  void init() {
    currentEmergencyId = _storage.activeEmergencyId;
    isActivated = currentEmergencyId != null;
    ShakeDetectorService().start(_onShakeDetected);

    _statusSubscription ??= _connectivity.statusStream.listen((data) {
      final emergencyId = (data['emergencyId'] ?? data['emergency']?['id'])?.toString();
      final status = (data['status'] ?? data['emergency']?['status'])?.toString();
      final type = data['type']?.toString();
      final message = data['message']?.toString() ?? 'Actualización del centro de control';
      if (emergencyId != null && emergencyId == currentEmergencyId &&
          (status == 'resolved' || status == 'cancelled')) {
        unawaited(_finalizeFromRemoteStatus());
      }
      if (emergencyId != null && status != null) {
        unawaited(_emergencyRepository.addEmergencyLog(
          emergencyId: emergencyId,
          status: status,
          message: message,
          source: 'control_center',
          type: type,
        ));
      }
    });

    _messageSubscription ??= _connectivity.messageStream.listen((data) {
      if (data['type'] == 'emergency_finalization_request') {
        unawaited(_handleRemoteFinalizationRequest(data));
      }
    });

    _backgroundSubscription ??= FlutterBackgroundService()
        .on('panic_activated')
        .listen((event) async {
      await _storage.reload();
      final id = _storage.activeEmergencyId;
      if (id != null && id != currentEmergencyId) {
        currentEmergencyId = id;
        isActivated = true;
        onStateChanged?.call();
      }
    });
  }

  Future<void> _onShakeDetected() async {
    final now = DateTime.now().millisecondsSinceEpoch;
    await _storage.reload();
    if (now - _storage.lastShakeTrigger < 5000) return;
    await _storage.setLastShakeTrigger(now);

    if (isActivated) {
      _connectivity.emit('mobile_reinforcements_request', {
        'emergencyId': currentEmergencyId,
        'message': 'REFUERZO SOLICITADO POR SACUDIDA',
        'trigger': 'shake',
        'timestamp': DateTime.now().toIso8601String(),
      });
      return;
    }
    try {
      if (await Vibration.hasVibrator() ?? false) {
        await Vibration.vibrate(pattern: [0, 200, 100, 200, 100, 500]);
      }
      await handlePanic(triggerType: 'shake');
    } catch (error) {
      debugPrint('Error activando SOS por sacudida: $error');
    }
  }

  Future<void> _finalizeFromRemoteStatus() async {
    try {
      await EvidenceCaptureService.instance.stop(reason: 'remote_emergency_closed');
    } catch (_) {}
    FlutterBackgroundService().invoke('stopService');
    await _storage.setActiveEmergencyId(null);
    await _storage.setEmergencyStartTime(null);
    try {
      await HomeWidget.updateWidget(name: 'PanicWidgetProvider');
    } catch (_) {}
    currentEmergencyId = null;
    isActivated = false;
    onStateChanged?.call();
  }

  Future<void> _handleRemoteFinalizationRequest(Map<String, dynamic> data) async {
    final incomingId = data['emergencyId']?.toString();
    if (incomingId == null || currentEmergencyId == null ||
        incomingId != currentEmergencyId) return;

    if (await Vibration.hasVibrator() ?? false) {
      await Vibration.vibrate(pattern: [0, 500, 200, 500]);
    }
    _showGlobalFinalizationDialog(
      data['action']?.toString() ?? 'resolve',
      data['notes']?.toString() ?? '',
    );
  }

  void _showGlobalFinalizationDialog(String action, String notes) {
    final context = navigatorKey.currentContext;
    if (context == null) return;
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 5, sigmaY: 5),
        child: AlertDialog(
          backgroundColor: AppTheme.slate900.withOpacity(0.96),
          title: Text(
            action == 'cancel' ? '¿ANULAR ALERTA?' : '¿FINALIZAR ALERTA?',
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          content: Text(
            'El centro de control solicita finalizar esta emergencia.\n\n'
            'Motivo: ${notes.isEmpty ? 'No especificado' : notes}\n\n'
            '¿Confirmás esta acción?',
            style: const TextStyle(color: Colors.white70),
          ),
          actions: [
            TextButton(
              onPressed: () {
                _connectivity.emit('emergency_finalization_rejected', {
                  'emergencyId': currentEmergencyId,
                  'reason': 'Usuario rechazó la finalización',
                });
                Navigator.pop(dialogContext);
              },
              child: const Text('NO, CONTINUAR', style: TextStyle(color: AppTheme.red600)),
            ),
            ElevatedButton(
              onPressed: () {
                _connectivity.emit('emergency_finalization_confirmed', {
                  'emergencyId': currentEmergencyId,
                  'action': action,
                  'notes': notes,
                });
                Navigator.pop(dialogContext);
                unawaited(deactivateEmergency(type: action));
              },
              child: const Text('SÍ, ACEPTAR'),
            ),
          ],
        ),
      ),
    );
  }

  Future<String?> showUserClosureDialog() async {
    final context = navigatorKey.currentContext;
    if (context == null) return null;
    return showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppTheme.slate900,
        title: const Text('Finalizar emergencia', style: TextStyle(color: Colors.white)),
        content: const Text(
          '¿Cómo querés cerrar esta alerta?',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, 'cancel'),
            child: const Text('ANULAR ALERTA'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, 'resolve'),
            child: const Text('EMERGENCIA RESUELTA'),
          ),
        ],
      ),
    );
  }

  Future<void> handlePanic({
    String triggerType = 'manual_long_press',
    bool isTest = false,
  }) async {
    if (await Vibration.hasVibrator() ?? false) {
      await Vibration.vibrate(duration: 500);
    } else {
      await HapticFeedback.heavyImpact();
    }

    if (isActivated && currentEmergencyId != null) {
      Position? position;
      try {
        position = await _locationService.determinePosition();
      } catch (_) {}
      _connectivity.emit('mobile_reinforcements_request', {
        'emergencyId': currentEmergencyId,
        'message': 'USUARIO SOLICITANDO ASISTENCIA INMEDIATA (RE-PÁNICO)',
        'trigger': triggerType,
        'location': position == null
            ? null
            : {'latitude': position.latitude, 'longitude': position.longitude},
        'timestamp': DateTime.now().toIso8601String(),
      });
      return;
    }

    // El registro local se crea antes de GPS/red: la alerta no depende de ellos.
    isActivated = true;
    final emergencyId = 'EMG_${DateTime.now().millisecondsSinceEpoch}';
    currentEmergencyId = emergencyId;
    await _storage.setActiveEmergencyId(emergencyId);
    await _storage.setEmergencyStartTime(DateTime.now().millisecondsSinceEpoch);
    onStateChanged?.call();
    final evidenceStarter = onEmergencyStarted;
    if (evidenceStarter != null) {
      unawaited(evidenceStarter(emergencyId).catchError((error) {
        debugPrint('La captura de evidencia no pudo iniciar; SOS continúa: $error');
      }));
    }

    try {
      Map<String, dynamic> userProfile = {};
      try {
        final rawProfile = _storage.userProfile;
        if (rawProfile != null) userProfile = Map<String, dynamic>.from(jsonDecode(rawProfile));
      } catch (_) {}
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) userProfile.putIfAbsent('uid', () => user.uid);

      List<dynamic> contacts = [];
      try {
        final rawContacts = _storage.contacts;
        if (rawContacts != null) contacts = jsonDecode(rawContacts) as List<dynamic>;
      } catch (_) {}

      try {
        await HomeWidget.updateWidget(name: 'PanicWidgetProvider');
      } catch (error) {
        debugPrint('No se pudo actualizar widget SOS: $error');
      }

      await _connectivity.emitReliable('emergency_activated', {
        'emergencyId': emergencyId,
        'triggerType': triggerType,
        'userProfile': {
          if (userProfile['uid'] != null) 'uid': userProfile['uid'],
          if (userProfile['fullName'] != null) 'fullName': userProfile['fullName'],
        },
        'contacts': <dynamic>[],
        'location': null,
        'locationStatus': 'pending',
        'timestamp': DateTime.now().toUtc().toIso8601String(),
      });

      Position? position;
      Map<String, String> addressInfo = {
        'street': 'Ubicación no disponible',
        'city': 'No identificada',
        'neighborhood': 'No identificado',
        'referencePoint': 'La ubicación se actualizará cuando esté disponible',
      };
      try {
        position = await _locationService.determinePosition()
            .timeout(const Duration(seconds: 8));
        try {
          addressInfo = await _locationService.getEnrichedAddress(position)
              .timeout(const Duration(seconds: 4));
        } catch (error) {
          debugPrint('Geocodificación omitida; se conserva GPS: $error');
        }
      } catch (error) {
        debugPrint('SOS continúa sin GPS inicial: $error');
      }

      if (position != null) {
        await _connectivity.emitReliable('location_update', {
          'emergencyId': emergencyId,
          'location': {
            'latitude': position.latitude,
            'longitude': position.longitude,
            'accuracy': position.accuracy,
            'source': 'gps',
            'capturedAt': position.timestamp.toUtc().toIso8601String(),
            'address': addressInfo,
          },
          'timestamp': DateTime.now().toUtc().toIso8601String(),
        });
        try {
          await _emergencyRepository.createEmergencyRecord(
            emergencyId: emergencyId,
            userProfile: userProfile,
            contacts: contacts,
            latitude: position.latitude,
            longitude: position.longitude,
            addressInfo: addressInfo,
            triggerType: triggerType,
          );
        } catch (error) {
          debugPrint('Registro Firestore pendiente/no disponible: $error');
        }
        try {
          await EmergencyNotificationService().notifyContacts(
            contacts: contacts,
            emergencyId: emergencyId,
            position: position,
            userName: userProfile['fullName'] ?? 'Usuario',
            isTest: isTest,
          );
        } catch (error) {
          debugPrint('No se pudo notificar contactos: $error');
        }
      }
      try {
        await FlutterBackgroundService().startService();
      } catch (error) {
        debugPrint('No se pudo iniciar seguimiento background: $error');
      }
    } catch (error) {
      // La emergencia permanece activa y en cola aunque fallen servicios secundarios.
      debugPrint('SOS guardado localmente; falló una operación secundaria: $error');
      onStateChanged?.call();
    }
  }

  Future<bool> deactivateEmergency({String? type}) async {
    if (currentEmergencyId != null && type == null) {
      final selected = await showUserClosureDialog();
      if (selected == null) return false;
      return deactivateEmergency(type: selected);
    }

    final emergencyId = currentEmergencyId;
    if (emergencyId != null) {
      _connectivity.emit('emergency_finalization_confirmed', {
        'emergencyId': emergencyId,
        'action': type,
        'notes': 'Finalizado por el usuario desde la app móvil',
      });
      try {
        await _emergencyRepository.updateEmergencyStatus(
          emergencyId: emergencyId,
          status: type == 'resolve' ? 'resolved_by_user' : 'cancelled_by_user',
          closureType: type,
        );
      } catch (error) {
        // No borrar el estado local si el cierre no pudo persistirse.
        debugPrint('No se pudo persistir el cierre; se conserva emergencia activa: $error');
        return false;
      }
    }

    try {
      await EvidenceCaptureService.instance.stop(reason: 'emergency_closed');
    } catch (_) {}
    FlutterBackgroundService().invoke('stopService');
    await _storage.setActiveEmergencyId(null);
    await _storage.setEmergencyStartTime(null);
    try {
      await HomeWidget.updateWidget(name: 'PanicWidgetProvider');
    } catch (_) {}
    currentEmergencyId = null;
    isActivated = false;
    onStateChanged?.call();

    final context = navigatorKey.currentContext;
    if (context != null) {
      Future.microtask(() {
        if (navigatorKey.currentState?.mounted == true) {
          Navigator.of(context).popUntil((route) => route.isFirst);
        }
      });
    }
    return true;
  }
}
