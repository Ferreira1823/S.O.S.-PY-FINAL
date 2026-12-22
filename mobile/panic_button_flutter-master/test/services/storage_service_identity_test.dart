import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:panic_button_flutter/services/storage_service.dart';

void main() {
  final storage = StorageService();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await storage.init();
  });

  test('clearUserData removes the previous citizen profile and contacts', () async {
    await storage.saveUserProfile('{"uid":"user-a","fullName":"Ciudadano A"}');
    await storage.saveContacts('[{"name":"Contacto A"}]');
    await storage.setActiveEmergencyId('EMG-A');
    await storage.setEmergencyStartTime(123456);

    await storage.clearUserData();

    expect(storage.userProfile, isNull);
    expect(storage.contacts, isNull);
    expect(storage.activeEmergencyId, isNull);
    expect(storage.emergencyStartTime, isNull);
  });

  test('clearUserData keeps dashboard configuration and biometric preference', () async {
    await storage.saveDashboardConfig('https://dashboard.example', 'test-token');
    await storage.setUseBiometrics(true);

    await storage.clearUserData();

    expect(storage.dashboardUrl, 'https://dashboard.example');
    expect(storage.dashboardToken, 'test-token');
    expect(storage.useBiometrics, isTrue);
  });
}
