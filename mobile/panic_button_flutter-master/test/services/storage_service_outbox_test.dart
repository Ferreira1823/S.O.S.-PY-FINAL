import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:panic_button_flutter/services/storage_service.dart';

void main() {
  final storage = StorageService();
  const ownerA = 'firebase-user-a';
  const ownerB = 'firebase-user-b';
  const serverA = 'https://api-a.example';
  const serverB = 'https://api-b.example';

  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'biometric_ci': '1234567',
      'biometric_pass': 'legacy-password',
      'use_biometrics': true,
    });
    await storage.init();
  });

  Map<String, dynamic> envelope(String id, String emergencyId, String type) => {
    'messageId': id,
    'type': type,
    'data': {'emergencyId': emergencyId},
    'createdAt': DateTime.utc(2026, 12, 20).toIso8601String(),
  };

  test('migration removes legacy biometric credentials from local preferences', () async {
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('biometric_ci'), isNull);
    expect(prefs.getString('biometric_pass'), isNull);
    expect(storage.useBiometrics, isTrue);
  });

  test('concurrent enqueues do not overwrite each other', () async {
    await Future.wait([
      storage.enqueueCriticalMessage(envelope('sos-1', 'EMG-1', 'emergency_activated'), ownerUid: ownerA, serverScope: serverA),
      storage.enqueueCriticalMessage(envelope('loc-1', 'EMG-1', 'location_update'), ownerUid: ownerA, serverScope: serverA),
    ]);
    final pending = await storage.getPendingCriticalMessages(ownerUid: ownerA, serverScope: serverA);
    expect(pending.map((item) => item['messageId']).toSet(), {'sos-1', 'loc-1'});
  });

  test('full outbox replacement is serialized with concurrent enqueue', () async {
    await Future.wait([
      storage.savePendingCriticalMessages(
        [envelope('saved-1', 'EMG-SAVED', 'emergency_activated')],
        ownerUid: ownerA, serverScope: serverA,
      ),
      storage.enqueueCriticalMessage(
        envelope('queued-1', 'EMG-QUEUED', 'emergency_activated'),
        ownerUid: ownerA, serverScope: serverA,
      ),
    ]);
    final pending = await storage.getPendingCriticalMessages(ownerUid: ownerA, serverScope: serverA);
    expect(pending.map((item) => item['messageId']).toSet(), {'saved-1', 'queued-1'});
  });

  test('ACK requires matching emergencyId and only affects the matching scoped queue', () async {
    await storage.enqueueCriticalMessage(envelope('sos-2', 'EMG-2', 'emergency_activated'), ownerUid: ownerA, serverScope: serverA);
    await storage.acknowledgeCriticalMessage('sos-2', emergencyId: 'EMG-OTHER', ownerUid: ownerA, serverScope: serverA);
    expect(await storage.getPendingCriticalMessages(ownerUid: ownerA, serverScope: serverA), hasLength(1));
    await storage.acknowledgeCriticalMessage('sos-2', emergencyId: 'EMG-2', ownerUid: ownerA, serverScope: serverA);
    expect(await storage.getPendingCriticalMessages(ownerUid: ownerA, serverScope: serverA), isEmpty);
  });

  test('re-enqueue updates latest location but preserves original SOS activation', () async {
    await storage.enqueueCriticalMessage(envelope('sos-3', 'EMG-3', 'emergency_activated'), ownerUid: ownerA, serverScope: serverA);
    await storage.enqueueCriticalMessage({...envelope('sos-3', 'EMG-3', 'emergency_activated'), 'createdAt': 'later'}, ownerUid: ownerA, serverScope: serverA);
    await storage.enqueueCriticalMessage(envelope('loc-3', 'EMG-3', 'location_update'), ownerUid: ownerA, serverScope: serverA);
    await storage.enqueueCriticalMessage({...envelope('loc-3', 'EMG-3', 'location_update'), 'createdAt': 'newer-location'}, ownerUid: ownerA, serverScope: serverA);
    final pending = await storage.getPendingCriticalMessages(ownerUid: ownerA, serverScope: serverA);
    expect(pending.singleWhere((item) => item['messageId'] == 'sos-3')['createdAt'], isNot('later'));
    expect(pending.singleWhere((item) => item['messageId'] == 'loc-3')['createdAt'], 'newer-location');
  });

  test('outbox is isolated by Firebase owner and server scope', () async {
    await storage.enqueueCriticalMessage(envelope('sos-a', 'EMG-A', 'emergency_activated'), ownerUid: ownerA, serverScope: serverA);
    await storage.enqueueCriticalMessage(envelope('sos-b', 'EMG-B', 'emergency_activated'), ownerUid: ownerB, serverScope: serverA);
    await storage.enqueueCriticalMessage(envelope('sos-c', 'EMG-C', 'emergency_activated'), ownerUid: ownerA, serverScope: serverB);
    expect((await storage.getPendingCriticalMessages(ownerUid: ownerA, serverScope: serverA)).map((x) => x['messageId']), ['sos-a']);
    expect((await storage.getPendingCriticalMessages(ownerUid: ownerB, serverScope: serverA)).map((x) => x['messageId']), ['sos-b']);
    expect((await storage.getPendingCriticalMessages(ownerUid: ownerA, serverScope: serverB)).map((x) => x['messageId']), ['sos-c']);
  });

  test('legacy global outbox is retained but not mixed into scoped queues', () async {
    SharedPreferences.setMockInitialValues({'pending_critical_messages': '[{"messageId":"legacy"}]'});
    await storage.init();
    expect(storage.hasUnattributedLegacyPendingMessages, isTrue);
    expect(await storage.getPendingCriticalMessages(ownerUid: ownerA, serverScope: serverA), isEmpty);
  });
}
