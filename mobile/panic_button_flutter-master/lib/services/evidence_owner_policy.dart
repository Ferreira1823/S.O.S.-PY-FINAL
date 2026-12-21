/// Evita que evidencias locales se atribuyan a otra cuenta tras un cambio de sesión.
/// Los registros antiguos sin UID verificable quedan bloqueados para revisión manual.
bool canUploadEvidenceForUser({required String? evidenceOwnerUid, required String? currentUserUid}) {
  if (evidenceOwnerUid == null || evidenceOwnerUid.trim().isEmpty) return false;
  if (currentUserUid == null || currentUserUid.trim().isEmpty) return false;
  return evidenceOwnerUid == currentUserUid;
}
