import 'dart:convert';
import 'dart:math';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

abstract interface class PoliceOutboxStorage {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> delete(String key);
}

class _SecurePoliceOutboxStorage implements PoliceOutboxStorage {
  static const _storage = FlutterSecureStorage();
  @override
  Future<String?> read(String key) => _storage.read(key: key);
  @override
  Future<void> write(String key, String value) => _storage.write(key: key, value: value);
  @override
  Future<void> delete(String key) => _storage.delete(key: key);
}

class PoliceOutboxResult {
  final List<String> sentIds;
  final List<String> discardedIds;
  final List<String> pendingIds;
  const PoliceOutboxResult({
    required this.sentIds,
    required this.discardedIds,
    required this.pendingIds,
  });
  int get sent => sentIds.length;
  int get discarded => discardedIds.length;
  int get pending => pendingIds.length;
}

class PoliceOutbox {
  // Cada cola pertenece a una combinación exacta de servidor y UID Firebase.
  // La cola v1 global se deja intacta y no se reatribuye a ninguna identidad.
  final String ownerId;
  final String _storageKey;
  final PoliceOutboxStorage _storage;
  // Serializa read-modify-write para no perder acciones concurrentes.
  Future<void> _mutation = Future<void>.value();

  PoliceOutbox({
    required String serverUrl,
    required String accountId,
    PoliceOutboxStorage? storage,
  })  : ownerId = accountId.trim(),
        _storageKey = storageKeyFor(serverUrl: serverUrl, accountId: accountId),
        _storage = storage ?? _SecurePoliceOutboxStorage();

  static String storageKeyFor({
    required String serverUrl,
    required String accountId,
  }) {
    var server = serverUrl.trim();
    while (server.endsWith('/')) {
      server = server.substring(0, server.length - 1);
    }
    final account = accountId.trim();
    if (server.isEmpty || account.isEmpty) {
      throw ArgumentError('Servidor e identidad son obligatorios para abrir el outbox.');
    }
    final scope = base64Url.encode(utf8.encode('$server|$account')).replaceAll('=', '');
    return 'sospy_police_outbox_v2_$scope';
  }

  Future<T> _serialize<T>(Future<T> Function() action) {
    final operation = _mutation.then((_) => action());
    _mutation = operation.then<void>((_) {}, onError: (Object _) {});
    return operation;
  }

  Future<List<Map<String, dynamic>>> _read() async {
    final raw = await _storage.read(_storageKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];
      return decoded.whereType<Map>().map((item) => Map<String, dynamic>.from(item)).toList();
    } catch (_) { return []; }
  }

  Future<void> _write(List<Map<String, dynamic>> items) async {
    if (items.isEmpty) {
      await _storage.delete(_storageKey);
      return;
    }
    await _storage.write(_storageKey, jsonEncode(items));
  }

  String _newId() => 'pol_${DateTime.now().microsecondsSinceEpoch}_${Random.secure().nextInt(1 << 32)}';

  Future<String> enqueueAction(String method, String path, Map<String, dynamic> body) {
    return _serialize(() async {
      final items = await _read();
      final id = _newId();
      final payload = Map<String, dynamic>.from(body)..['clientEventId'] = id;
      items.add({
        'id': id, 'kind': 'action', 'method': method, 'path': path,
        'body': payload, 'createdAt': DateTime.now().toUtc().toIso8601String(),
      });
      await _write(items);
      return id;
    });
  }

  Future<void> enqueueLatestLocation(Map<String, dynamic> body) {
    return _serialize(() async {
      final items = await _read();
      items.removeWhere((item) => item['kind'] == 'location');
      items.add({
        'id': _newId(), 'kind': 'location', 'method': 'POST',
        'path': '/api/police/mobile/location', 'body': body,
        'createdAt': DateTime.now().toUtc().toIso8601String(),
      });
      await _write(items);
    });
  }

  Future<int> pendingCount() async => (await _read()).length;

  // Solo elimina la cola de la identidad/servidor de esta instancia.
  Future<void> clear() {
    return _serialize(() => _write(<Map<String, dynamic>>[]));
  }

  Future<Map<String, dynamic>?> _firstPending() {
    return _serialize(() async {
      final items = await _read();
      return items.isEmpty ? null : Map<String, dynamic>.from(items.first);
    });
  }

  Future<void> _removePending(String id) {
    return _serialize(() async {
      final items = await _read();
      items.removeWhere((item) => item['id']?.toString() == id);
      await _write(items);
    });
  }

  Future<PoliceOutboxResult> flush(Future<bool> Function(Map<String, dynamic>) send) async {
    final sentIds = <String>[];
    final discardedIds = <String>[];
    while (true) {
      final item = await _firstPending();
      if (item == null) break;
      final id = item['id']?.toString() ?? '';
      try {
        final accepted = await send(item);
        await _removePending(id);
        if (accepted) {
          sentIds.add(id);
        } else {
          discardedIds.add(id);
        }
      } catch (_) {
        break; // Mantener FIFO si falla red/servidor.
      }
    }
    final pending = await _read();
    return PoliceOutboxResult(
      sentIds: sentIds,
      discardedIds: discardedIds,
      pendingIds: pending.map((item) => item['id']?.toString() ?? '').toList(),
    );
  }
}
