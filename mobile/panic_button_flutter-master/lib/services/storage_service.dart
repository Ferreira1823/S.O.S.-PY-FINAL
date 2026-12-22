import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

abstract interface class SecureStorageAdapter {
  Future<String?> read({required String key});
  Future<void> write({required String key, required String value});
  Future<void> delete({required String key});
}

class FlutterSecureStorageAdapter implements SecureStorageAdapter {
  FlutterSecureStorageAdapter([FlutterSecureStorage? storage])
      : _storage = storage ?? const FlutterSecureStorage();
  final FlutterSecureStorage _storage;
  @override
  Future<String?> read({required String key}) => _storage.read(key: key);
  @override
  Future<void> write({required String key, required String value}) =>
      _storage.write(key: key, value: value);
  @override
  Future<void> delete({required String key}) => _storage.delete(key: key);
}

class StorageService {
  static final StorageService _instance = StorageService._internal();
  factory StorageService() => _instance;
  StorageService._internal() : _secureStorage = FlutterSecureStorageAdapter();
  StorageService.forTesting({required SecureStorageAdapter secureStorage})
      : _secureStorage = secureStorage;
  final SecureStorageAdapter _secureStorage;
  late SharedPreferences _prefs;
  // Serializa operaciones read-modify-write para no perder eventos SOS concurrentes.
  Future<void> _pendingMessageMutation = Future<void>.value();

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    // Migración: elimina credenciales biométricas heredadas almacenadas en texto plano.
    await _prefs.remove(_keyBiometricCi);
    await _prefs.remove(_keyBiometricPass);
    await _migrateLegacySecurityCode();
  }
  Future<void> reload() async {
    await _prefs.reload();
  }

  // Dashboard Config
  static const String _keyDashboardUrl = 'dashboard_url';
  static const String _keyDashboardToken = 'dashboard_token';
  static const String _keyLocalDashboardUrl = 'local_dashboard_url';

  Future<void> saveDashboardConfig(String url, String token) async {
    await _prefs.setString(_keyDashboardUrl, url);
    await _prefs.setString(_keyDashboardToken, token);
  }

  Future<void> saveLocalDashboardUrl(String url) async {
    await _prefs.setString(_keyLocalDashboardUrl, url);
  }

  String get dashboardUrl => _prefs.getString(_keyDashboardUrl) ?? 'https://emergency-dashboard-utyi.onrender.com';
  String get localDashboardUrl => _prefs.getString(_keyLocalDashboardUrl) ?? 'http://10.0.2.2:3002';
  String get dashboardToken => _prefs.getString(_keyDashboardToken) ?? '';

  // Security Code: active PINs exist only in platform secure storage.
  static const String _keySecurityCode = 'security_code';
  static const String _keySecureSecurityCode = 'sospy_security_pin_v1';
  static const String _keySecureLegacySecurityCode = 'sospy_legacy_security_pin_v1';

  Future<void> _migrateLegacySecurityCode() async {
    final legacyCode = _prefs.getString(_keySecurityCode);
    if (legacyCode == null || legacyCode.isEmpty) return;
    final existing = await _secureStorage.read(key: _keySecureLegacySecurityCode);
    if (existing == null) {
      await _secureStorage.write(key: _keySecureLegacySecurityCode, value: legacyCode);
    }
    final persisted = await _secureStorage.read(key: _keySecureLegacySecurityCode);
    if (persisted == legacyCode) await _prefs.remove(_keySecurityCode);
  }

  Future<void> saveSecurityCode(String code) async {
    if (!RegExp(r'^\d{6}$').hasMatch(code)) {
      throw ArgumentError('El PIN de seguridad debe contener exactamente seis dígitos');
    }
    await _secureStorage.write(key: _keySecureSecurityCode, value: code);
    final persisted = await _secureStorage.read(key: _keySecureSecurityCode);
    if (persisted != code) {
      throw StateError('No se pudo verificar el almacenamiento seguro del PIN');
    }
    await _secureStorage.delete(key: _keySecureLegacySecurityCode);
    await _prefs.remove(_keySecurityCode);
  }

  Future<String?> getSecurityCode() =>
      _secureStorage.read(key: _keySecureSecurityCode);

  Future<bool> get hasSecurityCode async =>
      (await getSecurityCode()) != null;

  Future<bool> get hasLegacySecurityCode async =>
      (await _secureStorage.read(key: _keySecureLegacySecurityCode)) != null;

  // Biometrics
  static const String _keyUseBiometrics = 'use_biometrics';
  static const String _keyBiometricCi = 'biometric_ci';
  static const String _keyBiometricPass = 'biometric_pass';

  Future<void> setUseBiometrics(bool value) async {
    await _prefs.setBool(_keyUseBiometrics, value);
    if (!value) {
      await _prefs.remove(_keyBiometricCi);
      await _prefs.remove(_keyBiometricPass);
    }
  }

  bool get useBiometrics => _prefs.getBool(_keyUseBiometrics) ?? false;

  // Nunca persistir CI ni contraseñas: biometría solo desbloquea una sesión Firebase.
  Future<void> clearBiometricCredentials() async {
    await _prefs.remove(_keyBiometricCi);
    await _prefs.remove(_keyBiometricPass);
    await _prefs.setBool(_keyUseBiometrics, false);
  }

  // User Profile
  static const String _keyUserProfile = 'user_profile';

  String? get userProfile => _prefs.getString(_keyUserProfile);

  Future<void> saveUserProfile(String profileJson) async {
    await _prefs.setString(_keyUserProfile, profileJson);
  }

  // Emergency Contacts
  static const String _keyContacts = 'emergency_contacts';

  String? get contacts => _prefs.getString(_keyContacts);

  Future<void> saveContacts(String contactsJson) async {
    await _prefs.setString(_keyContacts, contactsJson);
  }

  // Active Emergency State
  static const String _keyActiveEmergencyId = 'active_emergency_id';

  Future<void> setActiveEmergencyId(String? id) async {
    if (id == null) {
      await _prefs.remove(_keyActiveEmergencyId);
    } else {
      await _prefs.setString(_keyActiveEmergencyId, id);
    }
  }

  String? get activeEmergencyId => _prefs.getString(_keyActiveEmergencyId);

  // Outbox local de mensajes críticos: permite reintentar alertas SOS sin conexión.
  static const String _legacyPendingMessagesKey = 'pending_critical_messages';

  bool get hasUnattributedLegacyPendingMessages =>
      (_prefs.getString(_legacyPendingMessagesKey) ?? '').isNotEmpty;

  String _pendingMessagesKey({required String ownerUid, required String serverScope}) {
    final owner = ownerUid.trim();
    final server = serverScope.trim();
    if (owner.isEmpty || server.isEmpty) {
      throw ArgumentError('ownerUid y serverScope son obligatorios para la cola SOS');
    }
    final scope = base64Url.encode(utf8.encode('$server|$owner')).replaceAll('=', '');
    return 'pending_critical_messages_v2_$scope';
  }

  Future<List<Map<String, dynamic>>> getPendingCriticalMessages({
    required String ownerUid,
    required String serverScope,
  }) async {
    final raw = _prefs.getString(_pendingMessagesKey(ownerUid: ownerUid, serverScope: serverScope));
    if (raw == null || raw.isEmpty) return <Map<String, dynamic>>[];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return <Map<String, dynamic>>[];
      return decoded.whereType<Map>().map((item) => Map<String, dynamic>.from(item)).toList();
    } catch (_) {
      return <Map<String, dynamic>>[];
    }
  }

  Future<void> savePendingCriticalMessages(
    List<Map<String, dynamic>> messages, {
    required String ownerUid,
    required String serverScope,
  }) {
    return _serializePendingMessageMutation(() async {
      final key = _pendingMessagesKey(ownerUid: ownerUid, serverScope: serverScope);
      final snapshot = messages
          .map((message) => Map<String, dynamic>.from(message))
          .toList(growable: false);
      await _prefs.setString(key, jsonEncode(snapshot));
    });
  }

  Future<void> _serializePendingMessageMutation(Future<void> Function() action) {
    final operation = _pendingMessageMutation.then((_) => action());
    _pendingMessageMutation = operation.catchError((Object _) {});
    return operation;
  }

  Future<void> enqueueCriticalMessage(
    Map<String, dynamic> message, {
    required String ownerUid,
    required String serverScope,
  }) {
    return _serializePendingMessageMutation(() async {
      final key = _pendingMessagesKey(ownerUid: ownerUid, serverScope: serverScope);
      final messages = await getPendingCriticalMessages(ownerUid: ownerUid, serverScope: serverScope);
      final id = message['messageId'];
      if (id != null) {
        final existingIndex = messages.indexWhere((item) => item['messageId'] == id);
        if (existingIndex >= 0) {
          if (message['type'] == 'location_update') {
            messages[existingIndex] = Map<String, dynamic>.from(message);
            await _prefs.setString(key, jsonEncode(messages));
          }
          return;
        }
      }
      messages.add(Map<String, dynamic>.from(message));
      await _prefs.setString(key, jsonEncode(messages));
    });
  }

  Future<void> acknowledgeCriticalMessage(
    String messageId, {
    String? emergencyId,
    required String ownerUid,
    required String serverScope,
  }) {
    return _serializePendingMessageMutation(() async {
      final key = _pendingMessagesKey(ownerUid: ownerUid, serverScope: serverScope);
      final messages = await getPendingCriticalMessages(ownerUid: ownerUid, serverScope: serverScope);
      messages.removeWhere((item) {
        if (item['messageId'] != messageId || emergencyId == null || emergencyId.isEmpty) return false;
        final payload = item['data'];
        return payload is Map && payload['emergencyId']?.toString() == emergencyId;
      });
      await _prefs.setString(key, jsonEncode(messages));
    });
  }

  // Preferencias de captura de evidencias ciudadanas.
  static const String _keyEvidenceMode = 'sospy_evidence_mode';
  static const String _keyEvidenceFiles = 'sospy_evidence_files';
  static const String _keyActiveEvidence = 'sospy_active_evidence';

  String get evidenceMode => _prefs.getString(_keyEvidenceMode) ?? 'none';
  Future<void> saveEvidenceMode(String mode) async {
    const allowed = {'none', 'audio', 'video', 'audio_video'};
    if (!allowed.contains(mode)) throw ArgumentError('Modo de evidencia inválido');
    await _prefs.setString(_keyEvidenceMode, mode);
  }

  List<Map<String, dynamic>> get evidenceFiles {
    final raw = _prefs.getString(_keyEvidenceFiles);
    if (raw == null || raw.isEmpty) return <Map<String, dynamic>>[];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return <Map<String, dynamic>>[];
      return decoded.whereType<Map>().map((item) => Map<String, dynamic>.from(item)).toList();
    } catch (_) { return <Map<String, dynamic>>[]; }
  }

  Future<void> saveEvidenceFile(Map<String, dynamic> evidence) async {
    final files = evidenceFiles;
    files.add(evidence);
    await _prefs.setString(_keyEvidenceFiles, jsonEncode(files));
  }

  Future<void> updateEvidenceFileByClientId(String clientEvidenceId, Map<String, dynamic> updates) async {
    final files = evidenceFiles;
    final index = files.indexWhere((item) => item['clientEvidenceId'] == clientEvidenceId);
    if (index < 0) return;
    files[index] = {...files[index], ...updates};
    await _prefs.setString(_keyEvidenceFiles, jsonEncode(files));
  }

  Future<void> saveActiveEvidence(Map<String, dynamic>? evidence) async {
    if (evidence == null) {
      await _prefs.remove(_keyActiveEvidence);
    } else {
      await _prefs.setString(_keyActiveEvidence, jsonEncode(evidence));
    }
  }

  Map<String, dynamic>? get activeEvidence {
    final raw = _prefs.getString(_keyActiveEvidence);
    if (raw == null || raw.isEmpty) return null;
    try { return Map<String, dynamic>.from(jsonDecode(raw)); } catch (_) { return null; }
  }

  // Last Shake Trigger (for de-duplication)
  static const String _keyLastShakeTrigger = 'last_shake_trigger_timestamp';

  Future<void> setLastShakeTrigger(int timestamp) async {
    await _prefs.setInt(_keyLastShakeTrigger, timestamp);
  }

  int get lastShakeTrigger => _prefs.getInt(_keyLastShakeTrigger) ?? 0;

  // Emergency Start Time
  static const String _keyEmergencyStartTime = 'emergency_start_time';

  Future<void> setEmergencyStartTime(int? timestamp) async {
    if (timestamp == null) {
      await _prefs.remove(_keyEmergencyStartTime);
    } else {
      await _prefs.setInt(_keyEmergencyStartTime, timestamp);
    }
  }

  int? get emergencyStartTime => _prefs.getInt(_keyEmergencyStartTime);

  Future<void> clearUserData() async {
    // El perfil local pertenece a la sesión saliente y no debe sobrevivir al logout.
    await _prefs.remove(_keyUserProfile);
    await _prefs.remove(_keyContacts);
    await _prefs.remove(_keyActiveEmergencyId);
    await _prefs.remove(_keyEmergencyStartTime);
    // No borramos la configuración biométrica aquí si queremos que persista.
  }

  // First Run / Onboarding
  static const String _keyIsFirstRun = 'is_first_run';

  bool get isFirstRun => _prefs.getBool(_keyIsFirstRun) ?? true;

  Future<void> setFirstRun(bool value) async {
    await _prefs.setBool(_keyIsFirstRun, value);
  }

  // Firebase Config (Parametric)
  static const String _keyFirebaseEnabled = 'firebase_enabled';

  bool get firebaseEnabled => _prefs.getBool(_keyFirebaseEnabled) ?? false;

  Future<void> setFirebaseEnabled(bool value) async {
    await _prefs.setBool(_keyFirebaseEnabled, value);
  }

  // Simulation Mode (for onboarding/testing)
  static const String _keyIsSimulationMode = 'is_simulation_mode';

  bool get isSimulationMode => _prefs.getBool(_keyIsSimulationMode) ?? false;

  Future<void> setSimulationMode(bool value) async {
    await _prefs.setBool(_keyIsSimulationMode, value);
  }
}).hasMatch(code)) {
      throw ArgumentError('El PIN de seguridad debe contener exactamente seis dígitos');
    }
    await _secureStorage.write(key: _keySecureSecurityCode, value: code);
    final persisted = await _secureStorage.read(key: _keySecureSecurityCode);
    if (persisted != code) throw StateError('No se pudo verificar el almacenamiento seguro del PIN');
    await _secureStorage.delete(key: _keySecureLegacySecurityCode);
    await _prefs.remove(_keySecurityCode);
  }

  Future<String?> getSecurityCode() => _secureStorage.read(key: _keySecureSecurityCode);
  Future<bool> get hasSecurityCode async => (await getSecurityCode()) != null;
  Future<bool> get hasLegacySecurityCode async =>
      (await _secureStorage.read(key: _keySecureLegacySecurityCode)) != null;

  // Biometrics
  static const String _keyUseBiometrics = 'use_biometrics';
  static const String _keyBiometricCi = 'biometric_ci';
  static const String _keyBiometricPass = 'biometric_pass';

  Future<void> setUseBiometrics(bool value) async {
    await _prefs.setBool(_keyUseBiometrics, value);
    if (!value) {
      await _prefs.remove(_keyBiometricCi);
      await _prefs.remove(_keyBiometricPass);
    }
  }

  bool get useBiometrics => _prefs.getBool(_keyUseBiometrics) ?? false;

  // Nunca persistir CI ni contraseñas: biometría solo desbloquea una sesión Firebase.
  Future<void> clearBiometricCredentials() async {
    await _prefs.remove(_keyBiometricCi);
    await _prefs.remove(_keyBiometricPass);
    await _prefs.setBool(_keyUseBiometrics, false);
  }

  // User Profile
  static const String _keyUserProfile = 'user_profile';

  String? get userProfile => _prefs.getString(_keyUserProfile);

  Future<void> saveUserProfile(String profileJson) async {
    await _prefs.setString(_keyUserProfile, profileJson);
  }

  // Emergency Contacts
  static const String _keyContacts = 'emergency_contacts';

  String? get contacts => _prefs.getString(_keyContacts);

  Future<void> saveContacts(String contactsJson) async {
    await _prefs.setString(_keyContacts, contactsJson);
  }

  // Active Emergency State
  static const String _keyActiveEmergencyId = 'active_emergency_id';

  Future<void> setActiveEmergencyId(String? id) async {
    if (id == null) {
      await _prefs.remove(_keyActiveEmergencyId);
    } else {
      await _prefs.setString(_keyActiveEmergencyId, id);
    }
  }

  String? get activeEmergencyId => _prefs.getString(_keyActiveEmergencyId);

  // Outbox local de mensajes críticos: permite reintentar alertas SOS sin conexión.
  static const String _legacyPendingMessagesKey = 'pending_critical_messages';

  bool get hasUnattributedLegacyPendingMessages =>
      (_prefs.getString(_legacyPendingMessagesKey) ?? '').isNotEmpty;

  String _pendingMessagesKey({required String ownerUid, required String serverScope}) {
    final owner = ownerUid.trim();
    final server = serverScope.trim();
    if (owner.isEmpty || server.isEmpty) {
      throw ArgumentError('ownerUid y serverScope son obligatorios para la cola SOS');
    }
    final scope = base64Url.encode(utf8.encode('$server|$owner')).replaceAll('=', '');
    return 'pending_critical_messages_v2_$scope';
  }

  Future<List<Map<String, dynamic>>> getPendingCriticalMessages({
    required String ownerUid,
    required String serverScope,
  }) async {
    final raw = _prefs.getString(_pendingMessagesKey(ownerUid: ownerUid, serverScope: serverScope));
    if (raw == null || raw.isEmpty) return <Map<String, dynamic>>[];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return <Map<String, dynamic>>[];
      return decoded.whereType<Map>().map((item) => Map<String, dynamic>.from(item)).toList();
    } catch (_) {
      return <Map<String, dynamic>>[];
    }
  }

  Future<void> savePendingCriticalMessages(
    List<Map<String, dynamic>> messages, {
    required String ownerUid,
    required String serverScope,
  }) {
    return _serializePendingMessageMutation(() async {
      final key = _pendingMessagesKey(ownerUid: ownerUid, serverScope: serverScope);
      final snapshot = messages
          .map((message) => Map<String, dynamic>.from(message))
          .toList(growable: false);
      await _prefs.setString(key, jsonEncode(snapshot));
    });
  }

  Future<void> _serializePendingMessageMutation(Future<void> Function() action) {
    final operation = _pendingMessageMutation.then((_) => action());
    _pendingMessageMutation = operation.catchError((Object _) {});
    return operation;
  }

  Future<void> enqueueCriticalMessage(
    Map<String, dynamic> message, {
    required String ownerUid,
    required String serverScope,
  }) {
    return _serializePendingMessageMutation(() async {
      final key = _pendingMessagesKey(ownerUid: ownerUid, serverScope: serverScope);
      final messages = await getPendingCriticalMessages(ownerUid: ownerUid, serverScope: serverScope);
      final id = message['messageId'];
      if (id != null) {
        final existingIndex = messages.indexWhere((item) => item['messageId'] == id);
        if (existingIndex >= 0) {
          if (message['type'] == 'location_update') {
            messages[existingIndex] = Map<String, dynamic>.from(message);
            await _prefs.setString(key, jsonEncode(messages));
          }
          return;
        }
      }
      messages.add(Map<String, dynamic>.from(message));
      await _prefs.setString(key, jsonEncode(messages));
    });
  }

  Future<void> acknowledgeCriticalMessage(
    String messageId, {
    String? emergencyId,
    required String ownerUid,
    required String serverScope,
  }) {
    return _serializePendingMessageMutation(() async {
      final key = _pendingMessagesKey(ownerUid: ownerUid, serverScope: serverScope);
      final messages = await getPendingCriticalMessages(ownerUid: ownerUid, serverScope: serverScope);
      messages.removeWhere((item) {
        if (item['messageId'] != messageId || emergencyId == null || emergencyId.isEmpty) return false;
        final payload = item['data'];
        return payload is Map && payload['emergencyId']?.toString() == emergencyId;
      });
      await _prefs.setString(key, jsonEncode(messages));
    });
  }

  // Preferencias de captura de evidencias ciudadanas.
  static const String _keyEvidenceMode = 'sospy_evidence_mode';
  static const String _keyEvidenceFiles = 'sospy_evidence_files';
  static const String _keyActiveEvidence = 'sospy_active_evidence';

  String get evidenceMode => _prefs.getString(_keyEvidenceMode) ?? 'none';
  Future<void> saveEvidenceMode(String mode) async {
    const allowed = {'none', 'audio', 'video', 'audio_video'};
    if (!allowed.contains(mode)) throw ArgumentError('Modo de evidencia inválido');
    await _prefs.setString(_keyEvidenceMode, mode);
  }

  List<Map<String, dynamic>> get evidenceFiles {
    final raw = _prefs.getString(_keyEvidenceFiles);
    if (raw == null || raw.isEmpty) return <Map<String, dynamic>>[];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return <Map<String, dynamic>>[];
      return decoded.whereType<Map>().map((item) => Map<String, dynamic>.from(item)).toList();
    } catch (_) { return <Map<String, dynamic>>[]; }
  }

  Future<void> saveEvidenceFile(Map<String, dynamic> evidence) async {
    final files = evidenceFiles;
    files.add(evidence);
    await _prefs.setString(_keyEvidenceFiles, jsonEncode(files));
  }

  Future<void> updateEvidenceFileByClientId(String clientEvidenceId, Map<String, dynamic> updates) async {
    final files = evidenceFiles;
    final index = files.indexWhere((item) => item['clientEvidenceId'] == clientEvidenceId);
    if (index < 0) return;
    files[index] = {...files[index], ...updates};
    await _prefs.setString(_keyEvidenceFiles, jsonEncode(files));
  }

  Future<void> saveActiveEvidence(Map<String, dynamic>? evidence) async {
    if (evidence == null) {
      await _prefs.remove(_keyActiveEvidence);
    } else {
      await _prefs.setString(_keyActiveEvidence, jsonEncode(evidence));
    }
  }

  Map<String, dynamic>? get activeEvidence {
    final raw = _prefs.getString(_keyActiveEvidence);
    if (raw == null || raw.isEmpty) return null;
    try { return Map<String, dynamic>.from(jsonDecode(raw)); } catch (_) { return null; }
  }

  // Last Shake Trigger (for de-duplication)
  static const String _keyLastShakeTrigger = 'last_shake_trigger_timestamp';

  Future<void> setLastShakeTrigger(int timestamp) async {
    await _prefs.setInt(_keyLastShakeTrigger, timestamp);
  }

  int get lastShakeTrigger => _prefs.getInt(_keyLastShakeTrigger) ?? 0;

  // Emergency Start Time
  static const String _keyEmergencyStartTime = 'emergency_start_time';

  Future<void> setEmergencyStartTime(int? timestamp) async {
    if (timestamp == null) {
      await _prefs.remove(_keyEmergencyStartTime);
    } else {
      await _prefs.setInt(_keyEmergencyStartTime, timestamp);
    }
  }

  int? get emergencyStartTime => _prefs.getInt(_keyEmergencyStartTime);

  Future<void> clearUserData() async {
    // El perfil local pertenece a la sesión saliente y no debe sobrevivir al logout.
    await _prefs.remove(_keyUserProfile);
    await _prefs.remove(_keyContacts);
    await _prefs.remove(_keyActiveEmergencyId);
    await _prefs.remove(_keyEmergencyStartTime);
    // No borramos la configuración biométrica aquí si queremos que persista.
  }

  // First Run / Onboarding
  static const String _keyIsFirstRun = 'is_first_run';

  bool get isFirstRun => _prefs.getBool(_keyIsFirstRun) ?? true;

  Future<void> setFirstRun(bool value) async {
    await _prefs.setBool(_keyIsFirstRun, value);
  }

  // Firebase Config (Parametric)
  static const String _keyFirebaseEnabled = 'firebase_enabled';

  bool get firebaseEnabled => _prefs.getBool(_keyFirebaseEnabled) ?? false;

  Future<void> setFirebaseEnabled(bool value) async {
    await _prefs.setBool(_keyFirebaseEnabled, value);
  }

  // Simulation Mode (for onboarding/testing)
  static const String _keyIsSimulationMode = 'is_simulation_mode';

  bool get isSimulationMode => _prefs.getBool(_keyIsSimulationMode) ?? false;

  Future<void> setSimulationMode(bool value) async {
    await _prefs.setBool(_keyIsSimulationMode, value);
  }
}