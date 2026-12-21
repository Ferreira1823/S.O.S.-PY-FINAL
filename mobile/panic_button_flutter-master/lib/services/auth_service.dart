import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:local_auth/local_auth.dart';
import 'storage_service.dart';
import 'fcm_service.dart';
import 'dart:convert';
import 'dart:developer';
import 'package:http/http.dart' as http;

class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  FirebaseAuth get _auth => FirebaseAuth.instance;
  FirebaseFirestore get _firestore => FirebaseFirestore.instance;

  bool get _firebaseReady => Firebase.apps.isNotEmpty;
  void _requireFirebase() {
    if (!_firebaseReady) {
      throw StateError('Firebase no está configurado para esta plataforma.');
    }
  }
  final LocalAuthentication _localAuth = LocalAuthentication();
  final _storage = StorageService();

  Future<UserCredential?> login(String identifier, String password) async {
    _requireFirebase();
    try {
      var email = identifier;
      if (!identifier.contains('@')) {
        final cleanCI = identifier.replaceAll('.', '').trim();
        try {
          final query = await _firestore.collection('users')
              .where('dni', isEqualTo: cleanCI).limit(1).get();
          email = query.docs.isNotEmpty
              ? query.docs.first.get('email')
              : '$cleanCI@panicbutton.com';
        } catch (error) {
          log('No se pudo resolver CI en Firestore; se intenta formato legacy: $error');
          email = '$cleanCI@panicbutton.com';
        }
      }
      final credential = await _auth.signInWithEmailAndPassword(
        email: email, password: password,
      );
      await syncProfile();
      await FCMService().initialize();
      return credential;
    } catch (error) {
      log('Error en login: $error');
      rethrow;
    }
  }

  Future<UserCredential?> register({
    required String ci,
    required String fullName,
    required String email,
    required String phone,
    required String emergencyName,
    required String emergencyPhone,
    required String password,
  }) async {
    _requireFirebase();
    try {
      final dniQuery = await _firestore.collection('users')
          .where('dni', isEqualTo: ci).limit(1).get();
      if (dniQuery.docs.isNotEmpty) throw 'dni-already-in-use';

      final credential = await _auth.createUserWithEmailAndPassword(
        email: email, password: password,
      );
      final user = credential.user;
      if (user == null) return credential;

      final profile = <String, dynamic>{
        'uid': user.uid,
        'dni': ci,
        'fullName': fullName,
        'email': email,
        'phone': phone,
        'emergencyContact': {'name': emergencyName, 'phone': emergencyPhone},
        'contacts': [{
          'name': emergencyName,
          'phone': emergencyPhone,
          'role': 'Contacto de Emergencia Principal',
        }],
        'createdAt': FieldValue.serverTimestamp(),
        'bloodType': 'No especificado',
        'shareMedical': false,
      };
      await _firestore.collection('users').doc(user.uid).set(profile);

      final localProfile = Map<String, dynamic>.from(profile)
        ..['createdAt'] = DateTime.now().toIso8601String();
      await _storage.saveUserProfile(jsonEncode(localProfile));
      await _storage.saveContacts(jsonEncode(localProfile['contacts']));
      return credential;
    } on FirebaseAuthException {
      rethrow;
    } catch (error) {
      log('Error inesperado en registro: $error');
      rethrow;
    }
  }

  Future<void> syncProfile() async {
    if (!_firebaseReady) return;
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      if (!doc.exists) return;
      final data = doc.data();
      if (data == null) return;
      data['uid'] = uid;
      final sanitized = _sanitizeForLocal(data);
      await _storage.saveUserProfile(jsonEncode(sanitized));
      if (data['contacts'] != null) {
        await _storage.saveContacts(jsonEncode(data['contacts']));
      }
    } catch (error) {
      log('Error sincronizando perfil: $error');
    }
  }

  bool get isLoggedIn => _firebaseReady && _auth.currentUser != null;

  Future<bool> resumeSessionAfterBiometric() async {
    if (!_firebaseReady) return false;
    if (!await authenticateBiometric()) return false;
    if (_auth.currentUser == null) return false;
    await syncProfile();
    await FCMService().initialize();
    return _auth.currentUser != null;
  }

  Future<bool> authenticateBiometric() async {
    try {
      final canBiometric = await _localAuth.canCheckBiometrics;
      final canAuthenticate = canBiometric || await _localAuth.isDeviceSupported();
      if (!canAuthenticate) return false;
      return await _localAuth.authenticate(
        localizedReason: 'Autenticación para acceder a S.O.S.PY',
        biometricOnly: true,
      );
    } catch (error) {
      log('Error en biometría: $error');
      return false;
    }
  }

  Future<void> logout() async {
    if (_firebaseReady) await _auth.signOut();
    await _storage.clearUserData();
  }

  Map<String, dynamic> _sanitizeForLocal(Map<String, dynamic> data) {
    final sanitized = Map<String, dynamic>.from(data);
    data.forEach((key, value) {
      if (value is Timestamp) {
        sanitized[key] = value.toDate().toIso8601String();
      } else if (value is Map<String, dynamic>) {
        sanitized[key] = _sanitizeForLocal(value);
      } else if (value is List) {
        sanitized[key] = value.map((item) =>
          item is Map<String, dynamic> ? _sanitizeForLocal(item) : item
        ).toList();
      }
    });
    return sanitized;
  }

  Future<void> sendPasswordResetEmail({
    required String dni,
    required String email,
  }) async {
    _requireFirebase();
    final cleanCI = dni.replaceAll('.', '').trim();
    final matches = await _firestore.collection('users')
        .where('dni', isEqualTo: cleanCI)
        .where('email', isEqualTo: email.trim())
        .limit(1).get();
    if (matches.docs.isEmpty) {
      throw FirebaseAuthException(
        code: 'user-not-found',
        message: 'La combinación de Cédula y Correo no coincide con nuestros registros.',
      );
    }
    final result = await FirebaseFunctions.instance
        .httpsCallable('sendCustomPasswordReset').call({'email': email.trim()});
    if (result.data['success'] != true) {
      throw Exception(result.data['message'] ?? 'Error enviando el correo.');
    }
  }

  Future<Map<String, dynamic>?> lookupCitizen(String ci) async {
    try {
      final cleanCI = ci.replaceAll('.', '').trim();
      final response = await http.get(
        Uri.parse('https://turuc.com.py/api/contribuyente?ruc=$cleanCI'),
        headers: {'accept': 'application/json'},
      );
      if (response.statusCode != 200) return null;
      final body = jsonDecode(response.body);
      final name = body['data']?['razonSocial'];
      if (name == null) return null;
      return {'fullName': name.toString().toUpperCase(), 'ci': cleanCI};
    } catch (error) {
      log('Error consultando ciudadano: $error');
      return null;
    }
  }
}
