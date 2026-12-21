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
  test('solo ofrece evidencias pendientes al titular autenticado', () {
    final evidence = <String, dynamic>{
      'userUid': 'uid-A',
      'uploadConsent': 'ask',
      'status': 'stored_locally',
    };
    expect(canPromptEvidenceForUser(evidence: evidence, currentUserUid: 'uid-A'), isTrue);
    expect(canPromptEvidenceForUser(evidence: evidence, currentUserUid: 'uid-B'), isFalse);
  });

  test('permite reintento consentido fallido solo al titular', () {
    final evidence = <String, dynamic>{
      'userUid': 'uid-A',
      'uploadConsent': 'granted',
      'status': 'upload_failed',
    };
    expect(canPromptEvidenceForUser(evidence: evidence, currentUserUid: 'uid-A'), isTrue);
    expect(canPromptEvidenceForUser(evidence: evidence, currentUserUid: 'uid-B'), isFalse);
  });

  test('no vuelve a ofrecer evidencias rechazadas o ya subidas', () {
    final declined = <String, dynamic>{
      'userUid': 'uid-A',
      'uploadConsent': 'declined',
      'status': 'stored_locally',
    };
    final uploaded = <String, dynamic>{
      'userUid': 'uid-A',
      'uploadConsent': 'granted',
      'status': 'uploaded',
    };
    expect(canPromptEvidenceForUser(evidence: declined, currentUserUid: 'uid-A'), isFalse);
    expect(canPromptEvidenceForUser(evidence: uploaded, currentUserUid: 'uid-A'), isFalse);
  });

}
