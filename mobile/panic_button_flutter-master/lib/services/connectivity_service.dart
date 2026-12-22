import 'package:socket_io_client/socket_io_client.dart' as io;
import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'storage_service.dart';
import 'config_service.dart';

class ConnectivityService {
  static final ConnectivityService _instance = ConnectivityService._internal();
  factory ConnectivityService() => _instance;
  ConnectivityService._internal();

  io.Socket? _socket;
  final _storage = StorageService();
  Timer? _connectTimer;
  bool _isTryingFallback = false;
  bool _isFlushingOutbox = false;
  Timer? _outboxRetryTimer;
  Timer? _tokenRefreshTimer;
  Timer? _connectionWatchdogTimer;
  bool _isConnecting = false;
  bool _manualDisconnect = false;
  String? _socketOwnerUid;
  String? _socketServerScope;
  StreamSubscription<User?>? _authSubscription;

  final _connectionController = StreamController<bool>.broadcast();
  Stream<bool> get connectionStream => _connectionController.stream;
  final _messageController = StreamController<Map<String, dynamic>>.broadcast();
  Stream<Map<String, dynamic>> get messageStream => _messageController.stream;
  final _statusController = StreamController<Map<String, dynamic>>.broadcast();
  Stream<Map<String, dynamic>> get statusStream => _statusController.stream;
  bool get isConnected => _socket?.connected ?? false;

  Future<void> connect({bool isFallback = false}) async {
    _manualDisconnect = false;
    _authSubscription ??= FirebaseAuth.instance.authStateChanges().listen((authenticatedUser) {
      if (authenticatedUser == null) {
        disconnect();
      } else if (_socketOwnerUid != authenticatedUser.uid) {
        _manualDisconnect = false;
        connect(isFallback: false);
      }
    });
    if (_isConnecting) return;
    _isConnecting = true;
    try {
      if (_socket != null) {
        _socket!.disconnect();
        _socket = null;
      }
      _connectTimer?.cancel();
      _isTryingFallback = isFallback;
      final primaryUrl = _storage.dashboardUrl;
      final fallbackUrl = _storage.localDashboardUrl;
      final currentUrl = isFallback ? fallbackUrl : primaryUrl;
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        print('Conexión móvil aplazada: no hay sesión Firebase autenticada. El SOS local permanece en cola.');
        _connectionController.add(false);
        _startConnectionWatchdog();
        return;
      }
      _socketOwnerUid = user.uid;
      _socketServerScope = currentUrl;
      String? firebaseIdToken;
      try {
        firebaseIdToken = await user.getIdToken();
      } catch (e) {
        print('No se pudo obtener Firebase ID token: $e');
        _connectionController.add(false);
        _startConnectionWatchdog();
        return;
      }
      if (firebaseIdToken == null || firebaseIdToken.isEmpty ||
          FirebaseAuth.instance.currentUser?.uid != user.uid) {
        _connectionController.add(false);
        _startConnectionWatchdog();
        return;
      }

      _socket = io.io(
        '$currentUrl/mobile',
        io.OptionBuilder()
            .setTransports(['websocket'])
            .setAuth({'firebaseIdToken': firebaseIdToken})
            .enableAutoConnect()
            .enableForceNew()
            .setReconnectionAttempts(3)
            .setReconnectionDelay(2000)
            .build(),
      );

      _socket!.onConnect((_) {
        _connectTimer?.cancel();
        _connectionWatchdogTimer?.cancel();
        _connectionController.add(true);
        _flushPendingCriticalMessages();
        _outboxRetryTimer?.cancel();
        _outboxRetryTimer = Timer.periodic(const Duration(seconds: 20), (_) {
          _flushPendingCriticalMessages();
        });
        _tokenRefreshTimer?.cancel();
        _tokenRefreshTimer = Timer(const Duration(minutes: 50), () {
          connect(isFallback: _isTryingFallback);
        });
      });
      _socket!.onDisconnect((_) {
        _outboxRetryTimer?.cancel();
        _connectionController.add(false);
        if (!_manualDisconnect) _startConnectionWatchdog();
      });
      _socket!.onConnectError((err) {
        print('Error de conexión en $currentUrl: $err');
        _handleConnectionFailure();
      });
      _socket!.on('message', (data) {
        if (data is Map<String, dynamic>) unawaited(_processData(data));
      });
      _connectTimer = Timer(const Duration(seconds: 7), () {
        if (!isConnected) _handleConnectionFailure();
      });
    } finally {
      _isConnecting = false;
      final authenticatedUser = FirebaseAuth.instance.currentUser;
      if (!_manualDisconnect && authenticatedUser != null &&
          _socketOwnerUid != authenticatedUser.uid) {
        scheduleMicrotask(() => connect(isFallback: false));
      }
    }
  }

  void _startConnectionWatchdog() {
    if (_manualDisconnect || (_connectionWatchdogTimer?.isActive ?? false)) return;
    _connectionWatchdogTimer = Timer.periodic(const Duration(seconds: 20), (_) {
      if (!isConnected && !_isConnecting && !_manualDisconnect) {
        connect(isFallback: _isTryingFallback);
      }
    });
  }

  void _handleConnectionFailure() {
    if (_socket?.connected ?? false) return;
    _connectTimer?.cancel();
    final nextIsFallback = !_isTryingFallback;
    Future.delayed(const Duration(seconds: 2), () {
      if (!_manualDisconnect) connect(isFallback: nextIsFallback);
    });
  }

  void handleExternalMessage(Map<String, dynamic> data) {
    unawaited(_processData(data));
  }

  Future<void> _processData(Map<String, dynamic> data) async {
    final type = data['type'];
    if (type == 'emergency_received_ack' && data['messageId'] != null) {
      final ownerUid = FirebaseAuth.instance.currentUser?.uid;
      final serverScope = _socketServerScope;
      if (ownerUid != null && ownerUid == _socketOwnerUid && serverScope != null) {
        await _storage.acknowledgeCriticalMessage(
          data['messageId'].toString(),
          emergencyId: data['emergencyId']?.toString(),
          ownerUid: ownerUid,
          serverScope: serverScope,
        );
      }
    }
    if (type == 'message_rejected') _statusController.add(data);
    _messageController.add(data);
    if (type == 'emergency_status_update' ||
        type == 'emergency_status_changed' ||
        type == 'dashboard_response' ||
        type == 'emergency_finalization_request') {
      _statusController.add(data);
      final emergencyId = data['emergencyId'] ?? data['emergency']?['id'];
      final status = data['status'] ?? data['emergency']?['status'];
      final message = data['message'] ?? 'Actualización del centro de control';
      if (emergencyId != null && status != null) {
        if (!ConfigService().firebaseEnabled) return;
        try {
          final docId = emergencyId.toString();
          await FirebaseFirestore.instance.collection('emergency_history')
              .doc(docId).collection('logs').add({
            'status': status,
            'message': message,
            'timestamp': FieldValue.serverTimestamp(),
            'source': 'control_center',
            'type': type,
          });
          await FirebaseFirestore.instance.collection('emergency_history')
              .doc(docId).update({
            'currentStatus': status,
            'lastUpdate': FieldValue.serverTimestamp(),
          });
        } catch (e) {
          print('Error guardando log de estado en Firestore: $e');
        }
      }
    }
  }

  void emit(String type, Map<String, dynamic> data) {
    if (!isConnected) return;
    _socket!.emit('message', {
      'type': type,
      ...data,
      'timestamp': DateTime.now().toIso8601String(),
    });
  }

  Future<void> emitReliable(String type, Map<String, dynamic> data) async {
    final emergencyId = data['emergencyId']?.toString() ??
        DateTime.now().millisecondsSinceEpoch.toString();
    final messageId = (type == 'emergency_activated' || type == 'location_update')
        ? '${type}_${emergencyId}'
        : '${type}_${emergencyId}_${DateTime.now().microsecondsSinceEpoch}';
    final ownerUid = FirebaseAuth.instance.currentUser?.uid;
    final serverScope = _socketServerScope ??
        (_isTryingFallback ? _storage.localDashboardUrl : _storage.dashboardUrl);
    if (ownerUid == null || ownerUid.isEmpty) return;
    final envelope = <String, dynamic>{
      'messageId': messageId,
      'type': type,
      'data': data,
      'createdAt': DateTime.now().toUtc().toIso8601String(),
      'ownerUid': ownerUid,
      'serverScope': serverScope,
    };
    await _storage.enqueueCriticalMessage(
      envelope, ownerUid: ownerUid, serverScope: serverScope,
    );
    await _flushPendingCriticalMessages();
  }

  Future<void> _flushPendingCriticalMessages() async {
    final ownerUid = FirebaseAuth.instance.currentUser?.uid;
    final serverScope = _socketServerScope;
    if (!isConnected || _isFlushingOutbox || ownerUid == null ||
        ownerUid != _socketOwnerUid || serverScope == null) return;
    _isFlushingOutbox = true;
    try {
      final pending = await _storage.getPendingCriticalMessages(
        ownerUid: ownerUid, serverScope: serverScope,
      );
      for (final item in pending) {
        if (!isConnected || FirebaseAuth.instance.currentUser?.uid != ownerUid ||
            _socketOwnerUid != ownerUid || _socketServerScope != serverScope) break;
        if (item['ownerUid'] != ownerUid || item['serverScope'] != serverScope) continue;
        final data = item['data'];
        if (data is! Map) continue;
        _socket!.emit('message', {
          'type': item['type'],
          ...Map<String, dynamic>.from(data),
          'messageId': item['messageId'],
          'timestamp': item['createdAt'] ?? DateTime.now().toUtc().toIso8601String(),
        });
      }
    } catch (e) {
      print('No se pudo vaciar la cola SOS: $e');
    } finally {
      _isFlushingOutbox = false;
    }
  }

  Future<bool> testConnection(String url) async {
    final completer = Completer<bool>();
    io.Socket? testSocket;
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return false;
      final token = await user.getIdToken();
      if (token == null || token.isEmpty) return false;
      testSocket = io.io(
        '$url/mobile',
        io.OptionBuilder().setTransports(['websocket'])
            .setAuth({'firebaseIdToken': token}).enableForceNew().build(),
      );
      testSocket.onConnect((_) {
        if (!completer.isCompleted) completer.complete(true);
        testSocket?.disconnect();
      });
      testSocket.onConnectError((err) {
        if (!completer.isCompleted) completer.complete(false);
        testSocket?.disconnect();
      });
      testSocket.onError((err) {
        if (!completer.isCompleted) completer.complete(false);
        testSocket?.disconnect();
      });
      Timer(const Duration(seconds: 5), () {
        if (!completer.isCompleted) {
          completer.complete(false);
          testSocket?.disconnect();
        }
      });
      return await completer.future;
    } catch (e) {
      return false;
    }
  }

  void disconnect() {
    _manualDisconnect = true;
    _connectionWatchdogTimer?.cancel();
    _connectTimer?.cancel();
    _tokenRefreshTimer?.cancel();
    _outboxRetryTimer?.cancel();
    _socket?.disconnect();
    _socket = null;
    _socketOwnerUid = null;
    _socketServerScope = null;
  }
}
