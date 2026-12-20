import 'dart:convert';
import 'dart:math';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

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
  static const _storageKey = 'sospy_police_outbox_v1';
  static const _secureStorage = FlutterSecureStorage();

  Future<List<Map<String, dynamic>>> _read() async {
    final raw = await _secureStorage.read(key: _storageKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];
      return decoded.whereType<Map>().map((item) => Map<String, dynamic>.from(item)).toList();
    } catch (_) { return []; }
  }

  Future<void> _write(List<Map<String, dynamic>> items) async {
    if (items.isEmpty) {
      await _secureStorage.delete(key: _storageKey);
      return;
    }
    await _secureStorage.write(key: _storageKey, value: jsonEncode(items));
  }

  String _newId() => 'pol_${DateTime.now().microsecondsSinceEpoch}_${Random.secure().nextInt(1 << 32)}';

  Future<String> enqueueAction(String method, String path, Map<String, dynamic> body) async {
    final items = await _read();
    final id = _newId();
    final payload = Map<String, dynamic>.from(body)..['clientEventId'] = id;
    items.add({
      'id': id, 'kind': 'action', 'method': method, 'path': path,
      'body': payload, 'createdAt': DateTime.now().toUtc().toIso8601String(),
    });
    await _write(items);
    return id;
  }

  Future<void> enqueueLatestLocation(Map<String, dynamic> body) async {
    final items = await _read();
    items.removeWhere((item) => item['kind'] == 'location');
    items.add({
      'id': _newId(), 'kind': 'location', 'method': 'POST',
      'path': '/api/police/mobile/location', 'body': body,
      'createdAt': DateTime.now().toUtc().toIso8601String(),
    });
    await _write(items);
  }

  Future<int> pendingCount() async => (await _read()).length;

  // Nunca reenviar acciones de una sesión anterior al cambiar de agente.
  Future<void> clear() async => _write(<Map<String, dynamic>>[]);

  Future<PoliceOutboxResult> flush(Future<bool> Function(Map<String, dynamic>) send) async {
    final sentIds = <String>[];
    final discardedIds = <String>[];
    var items = await _read();
    while (items.isNotEmpty) {
      final item = items.first;
      final id = item['id']?.toString() ?? '';
      try {
        final accepted = await send(item);
        items.removeAt(0);
        if (accepted) {
          sentIds.add(id);
        } else {
          discardedIds.add(id);
        }
        await _write(items);
      } catch (_) {
        break; // Mantener FIFO si falla red/servidor.
      }
    }
    return PoliceOutboxResult(
      sentIds: sentIds,
      discardedIds: discardedIds,
      pendingIds: items.map((item) => item['id']?.toString() ?? '').toList(),
    );
  }
}
