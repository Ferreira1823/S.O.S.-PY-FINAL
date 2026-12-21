import 'dart:io' show Platform;

import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:geolocator/geolocator.dart';

class PermissionService {
  static final PermissionService _instance = PermissionService._internal();
  factory PermissionService() => _instance;
  PermissionService._internal();

  /// Devuelve permisos comunes sin consultar APIs exclusivas de Android en iOS.
  Future<Map<String, PermissionStatus>> checkAllPermissions() async {
    final permissions = <String, PermissionStatus>{
      'location': await Permission.location.status,
      'notification': await Permission.notification.status,
    };
    if (Platform.isAndroid) {
      permissions['battery'] =
          await Permission.ignoreBatteryOptimizations.status;
    } else {
      // iOS no expone el permiso Android de exclusión de optimización.
      permissions['battery'] = PermissionStatus.denied;
    }
    return permissions;
  }

  bool get supportsAndroidBatteryExemption => Platform.isAndroid;
  bool get supportsPhysicalButtonAccessibility => Platform.isAndroid;

  Future<bool> isBatteryOptimizationIgnored() async {
    if (!Platform.isAndroid) return false;
    return (await Permission.ignoreBatteryOptimizations.status).isGranted;
  }

  Future<bool> isLocationServiceEnabled() async {
    return Geolocator.isLocationServiceEnabled();
  }

  Future<PermissionStatus> requestLocationPermission() async {
    return Permission.locationWhenInUse.request();
  }

  Future<PermissionStatus> requestNotificationPermission() async {
    return Permission.notification.request();
  }

  Future<PermissionStatus> requestBatteryOptimizationExemption() async {
    if (!Platform.isAndroid) return PermissionStatus.denied;
    return Permission.ignoreBatteryOptimizations.request();
  }

  Future<void> requestAccessibilityPermission() async {
    if (!Platform.isAndroid) return;
    const platform =
        MethodChannel('com.example.panic_button_flutter/physical_buttons');
    try {
      await platform.invokeMethod('openAccessibilitySettings');
    } on PlatformException catch (e) {
      // La app sigue funcionando aunque el fabricante no exponga este ajuste.
      print('No se pudo abrir la configuración de accesibilidad: ${e.message}');
    }
  }

  Future<bool> isAccessibilityServiceEnabled() async {
    if (!Platform.isAndroid) return false;
    const platform =
        MethodChannel('com.example.panic_button_flutter/physical_buttons');
    try {
      return await platform.invokeMethod<bool>(
            'isAccessibilityServiceEnabled',
          ) ??
          false;
    } on PlatformException catch (e) {
      print('No se pudo comprobar accesibilidad: ${e.message}');
      return false;
    }
  }
}
