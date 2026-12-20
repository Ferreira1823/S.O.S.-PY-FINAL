import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:developer';
import 'notification_service.dart';
import 'connectivity_service.dart';
import 'home_controller.dart';

class FCMService {
  static final FCMService _instance = FCMService._internal();
  factory FCMService() => _instance;
  FCMService._internal();

  final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> initialize() async {
    final NotificationSettings settings = await _fcm.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      log('User granted permission');
    }

    await updateTokenInFirestore();

    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      log('FCM Foreground Message: ${message.data}');

      final data = message.data;
      final emergencyId = data['emergencyId'];
      final type = data['type'];

      // Evita duplicar avisos cuando el canal en tiempo real ya actualizó la UI.
      if (HomeController().isActivated &&
          HomeController().currentEmergencyId == emergencyId &&
          type != 'emergency_finalization_request') {
        log('Skip FCM notification: already handled by realtime channel');
        return;
      }

      if (message.notification != null || data.isNotEmpty) {
        final notificationId = emergencyId?.hashCode ??
            DateTime.now().millisecondsSinceEpoch ~/ 1000;

        NotificationService().showNotification(
          id: notificationId,
          title: message.notification?.title ?? _getTitleForType(type),
          body: message.notification?.body ?? _getBodyForData(data),
          payload: emergencyId,
        );
      }

      if (data.isNotEmpty) {
        ConnectivityService().handleExternalMessage(data);
      }
    });

    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      if (message.data.isNotEmpty) {
        ConnectivityService().handleExternalMessage(message.data);
      }
    });

    final RemoteMessage? initialMessage = await _fcm.getInitialMessage();
    if (initialMessage != null && initialMessage.data.isNotEmpty) {
      ConnectivityService().handleExternalMessage(initialMessage.data);
    }
  }

  String _getTitleForType(String? type) {
    switch (type) {
      case 'emergency_status_update':
        return 'ACTUALIZACIÓN DE ESTADO';
      case 'emergency_finalization_request':
        return '¿FINALIZAR ALERTA?';
      case 'dashboard_response':
        return 'MENSAJE DEL OPERADOR';
      default:
        return 'NOTIFICACIÓN DE SEGURIDAD';
    }
  }

  String _getBodyForData(Map<String, dynamic> data) {
    return data['message'] ?? data['body'] ?? 'Pulse para ver detalles';
  }

  Future<void> updateTokenInFirestore() async {
    try {
      final String? token = await _fcm.getToken();
      final user = FirebaseAuth.instance.currentUser;

      if (token != null && user != null) {
        await _firestore.collection('users').doc(user.uid).set({
          'fcmToken': token,
          'lastTokenUpdate': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
        log('FCM token synchronized');
      }
    } catch (e) {
      log('Error updating FCM token: $e');
    }
  }

  void onTokenRefresh() {
    _fcm.onTokenRefresh.listen((newToken) async {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        await _firestore.collection('users').doc(user.uid).update({
          'fcmToken': newToken,
        });
      }
    });
  }
}
