import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:sospy_police_response/police_outbox.dart';

class MemoryPoliceOutboxStorage implements PoliceOutboxStorage {
  final Map<String, String> values = {};

  @override
  Future<String?> read(String key) async {
    await Future<void>.delayed(const Duration(milliseconds: 1));
    return values[key];
  }

  @override
  Future<void> write(String key, String value) async {
    await Future<void>.delayed(const Duration(milliseconds: 1));
    values[key] = value;
  }

  @override
  Future<void> delete(String key) async {
    await Future<void>.delayed(const Duration(milliseconds: 1));
    values.remove(key);
  }
}

void main() {
  group('PoliceOutbox storage isolation', () {
    test('separates queues by Firebase account and server', () async {
      final storage = MemoryPoliceOutboxStorage();
      final agentOne = PoliceOutbox(
        serverUrl: 'https://api.example.py',
        accountId: 'agent-1',
        storage: storage,
      );
      final agentTwo = PoliceOutbox(
        serverUrl: 'https://api.example.py',
        accountId: 'agent-2',
        storage: storage,
      );
      final staging = PoliceOutbox(
        serverUrl: 'https://staging.example.py',
        accountId: 'agent-1',
        storage: storage,
      );

      await agentOne.enqueueAction('POST', '/action', {'agent': 1});
      expect(await agentOne.pendingCount(), 1);
      expect(await agentTwo.pendingCount(), 0);
      expect(await staging.pendingCount(), 0);
    });

    test('normalizes a trailing slash and rejects an empty scope', () {
      final first = PoliceOutbox.storageKeyFor(
        serverUrl: 'https://api.example.py/',
        accountId: 'agent-1',
      );
      final sameScope = PoliceOutbox.storageKeyFor(
        serverUrl: 'https://api.example.py',
        accountId: 'agent-1',
      );
      expect(first, sameScope);
      expect(
        () => PoliceOutbox.storageKeyFor(serverUrl: '', accountId: 'agent-1'),
        throwsArgumentError,
      );
      expect(
        () => PoliceOutbox.storageKeyFor(serverUrl: 'https://api.example.py', accountId: ''),
        throwsArgumentError,
      );
    });

    test('does not delete another account queue when clearing this scope', () async {
      final storage = MemoryPoliceOutboxStorage();
      final first = PoliceOutbox(
        serverUrl: 'https://api.example.py',
        accountId: 'agent-1',
        storage: storage,
      );
      final second = PoliceOutbox(
        serverUrl: 'https://api.example.py',
        accountId: 'agent-2',
        storage: storage,
      );
      await first.enqueueAction('POST', '/action', {'agent': 1});
      await second.enqueueAction('POST', '/action', {'agent': 2});
      await first.clear();
      expect(await first.pendingCount(), 0);
      expect(await second.pendingCount(), 1);
    });
  });

  group('PoliceOutbox concurrency and delivery', () {
    test('preserves all actions enqueued concurrently', () async {
      final outbox = PoliceOutbox(
        serverUrl: 'https://api.example.py',
        accountId: 'agent-1',
        storage: MemoryPoliceOutboxStorage(),
      );
      final ids = await Future.wait(List.generate(
        24,
        (index) => outbox.enqueueAction('POST', '/action', {'index': index}),
      ));
      expect(ids.toSet().length, 24);
      expect(await outbox.pendingCount(), 24);

      final result = await outbox.flush((_) async => true);
      expect(result.sent, 24);
      expect(result.pending, 0);
    });

    test('keeps a new action enqueued during flush', () async {
      final outbox = PoliceOutbox(
        serverUrl: 'https://api.example.py',
        accountId: 'agent-1',
        storage: MemoryPoliceOutboxStorage(),
      );
      final firstId = await outbox.enqueueAction('POST', '/first', {});
      final sendStarted = Completer<void>();
      final releaseSend = Completer<void>();
      final sentIds = <String>[];

      final flushing = outbox.flush((item) async {
        final id = item['id'].toString();
        if (id == firstId) {
          sendStarted.complete();
          await releaseSend.future;
        }
        sentIds.add(id);
        return true;
      });

      await sendStarted.future;
      final secondId = await outbox.enqueueAction('POST', '/second', {});
      releaseSend.complete();
      final result = await flushing;

      expect(sentIds, [firstId, secondId]);
      expect(result.pending, 0);
    });

    test('retains the failed event and later FIFO items when transport fails', () async {
      final outbox = PoliceOutbox(
        serverUrl: 'https://api.example.py',
        accountId: 'agent-1',
        storage: MemoryPoliceOutboxStorage(),
      );
      final firstId = await outbox.enqueueAction('POST', '/first', {});
      final secondId = await outbox.enqueueAction('POST', '/second', {});
      final result = await outbox.flush((_) async => throw Exception('offline'));
      expect(result.pendingIds, [firstId, secondId]);
    });

    test('replaces only the pending location for the same scoped queue', () async {
      final outbox = PoliceOutbox(
        serverUrl: 'https://api.example.py',
        accountId: 'agent-1',
        storage: MemoryPoliceOutboxStorage(),
      );
      await outbox.enqueueLatestLocation({'latitude': 1});
      await outbox.enqueueAction('POST', '/ack', {});
      await outbox.enqueueLatestLocation({'latitude': 2});
      expect(await outbox.pendingCount(), 2);
      final result = await outbox.flush((item) async => true);
      expect(result.sent, 2);
    });
  });

  group('PoliceOutboxResult', () {
    test('distinguishes sent, discarded and pending event IDs', () {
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
