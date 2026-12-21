import 'package:flutter_test/flutter_test.dart';
import 'package:panic_button_flutter/services/evidence_owner_policy.dart';

void main() {
  test('permite subir evidencia solo a la misma cuenta propietaria', () {
    expect(canUploadEvidenceForUser(evidenceOwnerUid: 'uid-A', currentUserUid: 'uid-A'), isTrue);
  });

  test('bloquea evidencia de otra cuenta', () {
    expect(canUploadEvidenceForUser(evidenceOwnerUid: 'uid-A', currentUserUid: 'uid-B'), isFalse);
  });

  test('bloquea registros heredados sin titular verificable', () {
    expect(canUploadEvidenceForUser(evidenceOwnerUid: null, currentUserUid: 'uid-A'), isFalse);
    expect(canUploadEvidenceForUser(evidenceOwnerUid: '', currentUserUid: 'uid-A'), isFalse);
  });

  test('bloquea si no existe sesión autenticada', () {
    expect(canUploadEvidenceForUser(evidenceOwnerUid: 'uid-A', currentUserUid: null), isFalse);
    expect(canUploadEvidenceForUser(evidenceOwnerUid: 'uid-A', currentUserUid: ''), isFalse);
  });
}
