import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:panic_button_flutter/services/storage_service.dart';

class FakeSecureStorage implements SecureStorageAdapter {
  final Map<String, String> values = {};
  bool failWrites = false;
  @override
  Future<String?> read({required String key}) async => values[key];
  @override
  Future<void> write({required String key, required String value}) async {
    if (failWrites) throw StateError('secure storage unavailable');
    values[key] = value;
  }
  @override
  Future<void> delete({required String key}) async { values.remove(key); }
}

void main() {
  late FakeSecureStorage secure;
  late StorageService storage;
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    secure = FakeSecureStorage();
    storage = StorageService.forTesting(secureStorage: secure);
  });

  test('does not create or return a default PIN', () async {
    await storage.init();
    expect(await storage.getSecurityCode(), isNull);
    expect(await storage.hasSecurityCode, isFalse);
    expect(await storage.hasLegacySecurityCode, isFalse);
  });

  test('migrates legacy PIN to secure storage without enabling it', () async {
    SharedPreferences.setMockInitialValues({'security_code': '1234'});
    await storage.init();
    final prefs = await SharedPreferences.getInstance();
    expect(secure.values['sospy_legacy_security_pin_v1'], '1234');
    expect(prefs.getString('security_code'), isNull);
    expect(await storage.getSecurityCode(), isNull);
    expect(await storage.hasSecurityCode, isFalse);
    expect(await storage.hasLegacySecurityCode, isTrue);
  });

  test('keeps plaintext legacy PIN if secure migration fails', () async {
    SharedPreferences.setMockInitialValues({'security_code': '1234'});
    secure.failWrites = true;
    await expectLater(storage.init(), throwsA(isA<StateError>()));
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('security_code'), '1234');
  });

  test('accepts only six digits and verifies secure write', () async {
    await storage.init();
    await expectLater(storage.saveSecurityCode('1234'), throwsA(isA<ArgumentError>()));
    await expectLater(storage.saveSecurityCode('12A456'), throwsA(isA<ArgumentError>()));
    await storage.saveSecurityCode('482916');
    expect(await storage.getSecurityCode(), '482916');
    expect(await storage.hasSecurityCode, isTrue);
  });

  test('replacing legacy PIN removes its secure legacy copy', () async {
    SharedPreferences.setMockInitialValues({'security_code': '1234'});
    await storage.init();
    await storage.saveSecurityCode('482916');
    expect(await storage.getSecurityCode(), '482916');
    expect(await storage.hasLegacySecurityCode, isFalse);
    expect(secure.values.containsKey('sospy_legacy_security_pin_v1'), isFalse);
  });
}
