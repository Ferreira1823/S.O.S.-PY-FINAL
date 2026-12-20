import 'package:flutter_test/flutter_test.dart';
import 'package:sospy_police_response/police_outbox.dart';

void main() {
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
