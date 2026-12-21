import 'dart:convert';
import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'storage_service.dart';
import 'evidence_owner_policy.dart';

class EvidenceUploadService {
  static final StorageService _storage = StorageService();
  static bool _prompting = false;

  static Future<void> askAndUpload(BuildContext context, Map<String, dynamic> evidence) async {
    final mode = evidence['mode']?.toString() ?? 'evidencia';
    final bytes = (evidence['sizeBytes'] as num?)?.toInt() ?? 0;
    final sizeLabel = bytes >= 1024 * 1024 ? '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB' : '${(bytes / 1024).toStringAsFixed(0)} KB';
    final ownerUid = evidence['userUid']?.toString();
    final initialUserUid = FirebaseAuth.instance.currentUser?.uid;
    if (!canUploadEvidenceForUser(evidenceOwnerUid: ownerUid, currentUserUid: initialUserUid)) {
      // No cambiar status/consent: el titular legítimo debe poder recuperar el pendiente al volver a iniciar sesión.
      await _storage.updateEvidenceFileByClientId(
        evidence['clientEvidenceId']?.toString() ?? '',
        {'lastUploadBlockReason': 'identity_mismatch', 'lastUploadBlockAt': DateTime.now().toUtc().toIso8601String()},
      );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Esta evidencia pertenece a otra sesión o no tiene titular verificable. Se conserva en el teléfono y no se enviará.'),
        ));
      }
      return;
    }
    final alreadyConsented = evidence['uploadConsent'] == 'granted';
    final consent = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: Text(alreadyConsented ? '¿Reintentar el envío?' : '¿Enviar evidencia al centro de monitoreo?'),
        content: Text('Archivo: $mode ($sizeLabel). ${alreadyConsented ? 'El envío anterior no se completó.' : 'La evidencia se enviará por conexión segura y quedará asociada a esta emergencia.'} El archivo original permanecerá guardado en este teléfono.'),
        actions: [
          TextButton(onPressed:()=>Navigator.pop(dialogContext,false),child:const Text('NO, CONSERVAR AQUÍ')),
          FilledButton(onPressed:()=>Navigator.pop(dialogContext,true),child:const Text('SÍ, ENVIAR')),
        ],
      ),
    );
    if (consent == null) return;
    // La cuenta puede cambiar mientras el diálogo está abierto: validar otra vez antes de enviar.
    final currentUser = FirebaseAuth.instance.currentUser;
    if (!canUploadEvidenceForUser(evidenceOwnerUid: ownerUid, currentUserUid: currentUser?.uid)) {
      await _storage.updateEvidenceFileByClientId(
        evidence['clientEvidenceId']?.toString() ?? '',
        {'lastUploadBlockReason': 'identity_changed_during_consent', 'lastUploadBlockAt': DateTime.now().toUtc().toIso8601String()},
      );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('La sesión cambió durante la confirmación. No se envió la evidencia; permanece en el teléfono.'),
        ));
      }
      return;
    }
    final clientId = evidence['clientEvidenceId']?.toString();
    if (clientId == null || clientId.isEmpty) return;
    if (!consent) {
      await _storage.updateEvidenceFileByClientId(clientId, {'uploadConsent':'declined','status':'stored_locally','consentDecisionAt':DateTime.now().toUtc().toIso8601String()});
      return;
    }
    await _storage.updateEvidenceFileByClientId(clientId, {'uploadConsent':'granted','status':'uploading','consentDecisionAt':DateTime.now().toUtc().toIso8601String()});
    try {
      final path = evidence['path']?.toString();
      if (path == null || !await File(path).exists()) throw Exception('El archivo local ya no está disponible');
      final user = FirebaseAuth.instance.currentUser;
      if (!canUploadEvidenceForUser(evidenceOwnerUid: ownerUid, currentUserUid: user?.uid)) throw Exception('La sesión ya no corresponde al titular de esta evidencia');
      final token = await user!.getIdToken(true);
      if (token == null || token.isEmpty) throw Exception('No se pudo validar la sesión');
      // Revalidar después de la operación asíncrona de renovación del token.
      if (!canUploadEvidenceForUser(evidenceOwnerUid: ownerUid, currentUserUid: FirebaseAuth.instance.currentUser?.uid)) {
        throw Exception('La sesión cambió durante la validación; la evidencia permanece en el teléfono');
      }
      final baseUri = Uri.parse(_storage.dashboardUrl);
      if (baseUri.scheme != 'https' && !(baseUri.scheme == 'http' && (baseUri.host == 'localhost' || baseUri.host == '10.0.2.2'))) throw Exception('La carga de evidencias requiere HTTPS');
      final base = _storage.dashboardUrl.replaceAll(RegExp(r'/$'), '');
      final emergencyId = evidence['emergencyId']?.toString();
      if (emergencyId == null || emergencyId.isEmpty) throw Exception('Expediente de emergencia inválido');
      final file = File(path);
      final mode = evidence['mode']?.toString() ?? 'video';
      final mime = mode == 'audio' ? 'audio/mp4' : 'video/mp4';
      final request = http.StreamedRequest('POST', Uri.parse('$base/api/mobile/emergencies/$emergencyId/evidence'));
      request.headers.addAll({
        'Authorization':'Bearer $token',
        'Content-Type':mime,
        'X-Evidence-Consent':'yes',
        'X-Evidence-Client-Id':clientId,
        'X-Evidence-Mode':mode,
        'X-Evidence-Started-At':evidence['startedAt']?.toString() ?? '',
        'X-Evidence-Stopped-At':evidence['stoppedAt']?.toString() ?? DateTime.now().toUtc().toIso8601String(),
      });
      request.contentLength = await file.length();
      final client = http.Client();
      try {
        final responseFuture = client.send(request);
        await request.sink.addStream(file.openRead());
        await request.sink.close();
        final streamedResponse = await responseFuture.timeout(const Duration(minutes:5));
        final response = await http.Response.fromStream(streamedResponse);
        final data = response.body.isEmpty ? <String,dynamic>{} : jsonDecode(response.body) as Map<String,dynamic>;
        if (response.statusCode < 200 || response.statusCode >= 300) throw Exception(data['error']?.toString() ?? 'Error HTTP ${response.statusCode}');
        await _storage.updateEvidenceFileByClientId(clientId, {
          'status':'uploaded', 'serverEvidenceId':data['evidenceId'],
          'uploadedAt':data['uploadedAt'] ?? DateTime.now().toUtc().toIso8601String(),
          'sha256':data['sha256'], 'uploadError':null,
        });
      } finally { client.close(); }
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Evidencia enviada al centro de monitoreo. El original sigue en el teléfono.')));
    } catch (error) {
      await _storage.updateEvidenceFileByClientId(clientId, {'status':'upload_failed','uploadError':error.toString()});
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('No se pudo enviar la evidencia. Se conserva en el teléfono: $error')));
    }
  }

  static Future<void> promptPending(BuildContext context) async {
    if (_prompting || !context.mounted) return;
    final currentUid = FirebaseAuth.instance.currentUser?.uid;
    if (currentUid == null || currentUid.isEmpty) return;
    final pending = _storage.evidenceFiles.where((item) =>
      canPromptEvidenceForUser(evidence: item, currentUserUid: currentUid)
    ).toList();
    if (pending.isEmpty) return;
    _prompting = true;
    try { await askAndUpload(context, pending.first); } finally { _prompting = false; }
  }
}
