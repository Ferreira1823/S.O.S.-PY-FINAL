import 'package:flutter_test/flutter_test.dart';
import 'package:sospy_police_response/police_outbox.dart';

void main() {
  group('PoliceOutbox storage isolation', () {
    test('separates queues by Firebase account', () {
      final first = PoliceOutbox.storageKeyFor(
        serverUrl: 'https://api.example.py',
        accountId: 'agent-1',
      );
      final second = PoliceOutbox.storageKeyFor(
        serverUrl: 'https://api.example.py',
        accountId: 'agent-2',
      );
      expect(first, isNot(second));
      expect(first, startsWith('sospy_police_outbox_v2_'));
    });

    test('separates queues by server and normalizes a trailing slash', () {
      final first = PoliceOutbox.storageKeyFor(
        serverUrl: 'https://api.example.py/',
        accountId: 'agent-1',
      );
      final sameScope = PoliceOutbox.storageKeyFor(
        serverUrl: 'https://api.example.py',
        accountId: 'agent-1',
      );
      final otherServer = PoliceOutbox.storageKeyFor(
        serverUrl: 'https://staging.example.py',
        accountId: 'agent-1',
      );
      expect(first, sameScope);
      expect(first, isNot(otherServer));
    });

    test('rejects missing server or identity instead of using a shared queue', () {
      expect(
        () => PoliceOutbox.storageKeyFor(serverUrl: '', accountId: 'agent-1'),
        throwsArgumentError,
      );
      expect(
        () => PoliceOutbox.storageKeyFor(serverUrl: 'https://api.example.py', accountId: ''),
        throwsArgumentError,
      );
    });
  });

  group('PoliceOutboxResult', () {
    test('distinguishes each accepted event from rejected and pending events', () {
      const result = PoliceOutboxResult(
        sentIds: ['accepted-event'],
        discardedIds: ['rejected-event'],
        pendingIds: ['offline-event'],
      );
      expect(result.sent, 1);
      expect(result.discarded, 1);
      expect(result.pending, 1);
      expect(result.sentIds.contains('accepted-event'), isTrue);
      expect(result.sentIds.contains('rejected-event'), isFalse);
    });

    test('represents an empty flush', () {
      const result = PoliceOutboxResult(
        sentIds: [],
        discardedIds: [],
        pendingIds: [],
      );
      expect(result.sent, 0);
      expect(result.discarded, 0);
      expect(result.pending, 0);
    });
  });
}
