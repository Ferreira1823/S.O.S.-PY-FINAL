/// Evita que evidencias locales se atribuyan a otra cuenta tras un cambio de sesión.
/// Los registros antiguos sin UID verificable quedan bloqueados para revisión manual.
bool canUploadEvidenceForUser({required String? evidenceOwnerUid, required String? currentUserUid}) {
  if (evidenceOwnerUid == null || evidenceOwnerUid.trim().isEmpty) return false;
  if (currentUserUid == null || currentUserUid.trim().isEmpty) return false;
  return evidenceOwnerUid == currentUserUid;
}

/// Solo ofrece la carga pendiente al titular autenticado.
/// Una cuenta distinta no debe consumir ni bloquear el turno de una evidencia ajena.
bool canPromptEvidenceForUser({
  required Map<String, dynamic> evidence,
  required String? currentUserUid,
}) {
  if (!canUploadEvidenceForUser(
    evidenceOwnerUid: evidence['userUid']?.toString(),
    currentUserUid: currentUserUid,
  )) {
    return false;
  }

  final consent = evidence['uploadConsent']?.toString();
  final status = evidence['status']?.toString();
  return consent == 'ask' || (consent == 'granted' && status == 'upload_failed');
}
