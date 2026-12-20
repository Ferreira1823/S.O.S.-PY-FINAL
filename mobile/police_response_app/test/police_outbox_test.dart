import 'package:flutter_test/flutter_test.dart';
import 'package:sospy_police_response/police_outbox.dart';

void main() {
  group('PoliceOutboxResult', () {
    test('reports sent, discarded and pending counts independently', () {
      const result = PoliceOutboxResult(2, 1, 3);
      expect(result.sent, 2);
      expect(result.discarded, 1);
      expect(result.pending, 3);
    });

    test('represents an empty flush', () {
      const result = PoliceOutboxResult(0, 0, 0);
      expect(result.sent, 0);
      expect(result.discarded, 0);
      expect(result.pending, 0);
    });
  });
}
