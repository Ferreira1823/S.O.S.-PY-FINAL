import 'dart:async';
import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:socket_io_client/socket_io_client.dart' as IO;
import 'package:url_launcher/url_launcher.dart';

import 'police_background_tracking.dart';
import 'police_outbox.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  String? firebaseError;
  try {
    await Firebase.initializeApp();
    await PoliceBackgroundTracking.initialize();
  } catch (error) {
    firebaseError = 'Firebase no está configurado para esta aplicación. '
        'Agregue la configuración institucional Android/iOS y vuelva a iniciar. ($error)';
  }
  runApp(PoliceApp(firebaseError: firebaseError));
}

class PoliceApp extends StatelessWidget {
  const PoliceApp({super.key, this.firebaseError});
  final String? firebaseError;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'S.O.S.PY Policía',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xff123b5d),
        brightness: Brightness.dark,
      ),
      useMaterial3: true,
    ),
    home: firebaseError == null
        ? const PoliceLogin()
        : FirebaseSetupScreen(message: firebaseError!),
  );
}

class FirebaseSetupScreen extends StatelessWidget {
  const FirebaseSetupScreen({super.key, required this.message});
  final String message;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('S.O.S.PY · Configuración')),
    body: Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(message, textAlign: TextAlign.center),
      ),
    ),
  );
}

class PoliceLogin extends StatefulWidget {
  const PoliceLogin({super.key});
  @override
  State<PoliceLogin> createState() => _PoliceLoginState();
}

class _PoliceLoginState extends State<PoliceLogin> {
  static const _storage = FlutterSecureStorage();
  static const _serverKey = 'sospy_police_server_url_v1';
  final _server = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _storage.read(key: _serverKey).then((value) {
      if (mounted && value != null) _server.text = value;
    });
  }

  @override
  void dispose() {
    _server.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    final endpoint = Uri.tryParse(_server.text.trim());
    if (endpoint == null ||
        endpoint.host.isEmpty ||
        !(endpoint.scheme == 'https' ||
          (endpoint.scheme == 'http' &&
            (endpoint.host == 'localhost' || endpoint.host == '10.0.2.2')))) {
      setState(() => _error = 'Ingrese una URL HTTPS válida del servidor.');
      return;
    }
    setState(() { _busy = true; _error = null; });
    try {
      if (FirebaseAuth.instance.currentUser == null) {
        await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: _email.text.trim(),
          password: _password.text,
        );
      }
      final base = endpoint.toString().replaceAll(RegExp(r'/$'), '');
      await _storage.write(key: _serverKey, value: base);
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => PoliceHome(baseUrl: base)),
      );
    } on FirebaseAuthException catch (error) {
      setState(() => _error = error.message ?? 'No se pudo iniciar sesión.');
    } catch (error) {
      setState(() => _error = 'Error de acceso: $error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasSession = FirebaseAuth.instance.currentUser != null;
    return Scaffold(
      appBar: AppBar(title: const Text('S.O.S.PY · Acceso policial')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.local_police, size: 64),
                const SizedBox(height: 18),
                TextField(
                  controller: _server,
                  decoration: const InputDecoration(
                    labelText: 'Servidor institucional (HTTPS)',
                  ),
                  keyboardType: TextInputType.url,
                ),
                if (!hasSession) ...[
                  TextField(
                    controller: _email,
                    decoration: const InputDecoration(labelText: 'Correo institucional'),
                  ),
                  TextField(
                    controller: _password,
                    obscureText: true,
                    decoration: const InputDecoration(labelText: 'Contraseña'),
                  ),
                ] else
                  const Text('Sesión institucional conservada.'),
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.all(8),
                    child: Text(_error!, style: const TextStyle(color: Colors.redAccent)),
                  ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: _busy ? null : _login,
                  child: Text(_busy ? 'Conectando…' : 'Ingresar'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class PoliceApiException implements Exception {
  PoliceApiException(this.status, this.message);
  final int status;
  final String message;
  @override
  String toString() => message;
}

class PoliceHome extends StatefulWidget {
  const PoliceHome({super.key, required this.baseUrl});
  final String baseUrl;
  @override
  State<PoliceHome> createState() => _PoliceHomeState();
}

class _PoliceHomeState extends State<PoliceHome> with WidgetsBindingObserver {
  late final PoliceOutbox _outbox;
  String? _error;
  Map<String, dynamic>? _unit;
  List<dynamic> _assignments = [];
  bool _loading = false;
  bool _flushing = false;
  bool _tracking = false;
  bool _realtime = false;
  Timer? _refreshTimer;
  IO.Socket? _socket;
  StreamSubscription<String>? _tokenSubscription;
  StreamSubscription<RemoteMessage>? _messageSubscription;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final identity = FirebaseAuth.instance.currentUser?.uid ?? 'unauthenticated';
    _outbox = PoliceOutbox(serverUrl: widget.baseUrl, accountId: identity);
    _load();
    _flushOutbox();
    _initNotifications();
    _connectRealtime();
    _refreshTimer = Timer.periodic(const Duration(seconds: 20), (_) {
      _load(silent: true);
      _flushOutbox();
      _syncTracking();
    });
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    _socket?.disconnect();
    _socket?.dispose();
    _tokenSubscription?.cancel();
    _messageSubscription?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _load(silent: true);
      _connectRealtime();
      _syncTracking();
    }
  }

  Uri _uri(String path) => Uri.parse(
    '${widget.baseUrl.replaceAll(RegExp(r'/$'), '')}$path',
  );

  Future<Map<String, String>> _headers() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw Exception('Sesión institucional cerrada.');
    final token = await user.getIdToken(true);
    if (token == null || token.isEmpty) throw Exception('Token institucional no disponible.');
    return {'Authorization': 'Bearer $token', 'Content-Type': 'application/json'};
  }

  Future<dynamic> _request(String method, String path, {Map<String, dynamic>? body}) async {
    final headers = await _headers();
    late http.Response response;
    if (method == 'POST') {
      response = await http.post(_uri(path), headers: headers, body: jsonEncode(body ?? {}))
          .timeout(const Duration(seconds: 15));
    } else if (method == 'PATCH') {
      response = await http.patch(_uri(path), headers: headers, body: jsonEncode(body ?? {}))
          .timeout(const Duration(seconds: 15));
    } else {
      response = await http.get(_uri(path), headers: headers)
          .timeout(const Duration(seconds: 15));
    }
    final data = response.body.isEmpty ? <String, dynamic>{} : jsonDecode(response.body);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      final message = data is Map ? data['error']?.toString() : null;
      throw PoliceApiException(response.statusCode, message ?? 'Error HTTP ${response.statusCode}');
    }
    return data;
  }

  Future<void> _load({bool silent = false}) async {
    if (!silent && mounted) setState(() => _loading = true);
    try {
      final me = await _request('GET', '/api/police/mobile/me');
      final list = await _request('GET', '/api/police/mobile/assignments');
      if (!mounted) return;
      setState(() {
        _unit = me['unit'] is Map ? Map<String, dynamic>.from(me['unit']) : null;
        _assignments = List<dynamic>.from(list['assignments'] ?? []);
        _error = null;
      });
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<bool> _sendOutboxItem(Map<String, dynamic> item) async {
    // Si la sesión cambia mientras la app está abierta, jamás enviar la cola
    // de una identidad usando el token de otra.
    if (FirebaseAuth.instance.currentUser?.uid != _outbox.ownerId) {
      throw StateError('La identidad activa no coincide con la propietaria de la cola.');
    }
    try {
      await _request(
        item['method'].toString(),
        item['path'].toString(),
        body: Map<String, dynamic>.from(item['body'] as Map),
      );
      return true;
    } on PoliceApiException catch (error) {
      if ([400, 404, 409].contains(error.status)) return false;
      rethrow;
    }
  }

  Future<PoliceOutboxResult?> _flushOutbox() async {
    if (_flushing) return null;
    _flushing = true;
    try {
      final result = await _outbox.flush(_sendOutboxItem);
      if (mounted && (result.sent > 0 || result.discarded > 0)) setState(() {});
      return result;
    } finally {
      _flushing = false;
    }
  }

  Future<void> _action(String path, {String method = 'POST', Map<String, dynamic>? body}) async {
    final eventId = await _outbox.enqueueAction(method, path, body ?? {});
    final result = await _flushOutbox();
    await _load(silent: true);
    if (!mounted) return;
    final message = result?.sentIds.contains(eventId) == true
        ? 'Acción confirmada por el servidor.'
        : result?.discardedIds.contains(eventId) == true
            ? 'El servidor rechazó la acción. Verifique el estado con el centro de monitoreo.'
            : 'Acción guardada; pendiente de sincronización.';
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _sendLocation() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        throw Exception('Active el GPS del dispositivo.');
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        throw Exception('Permiso de ubicación no concedido.');
      }
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 12),
        ),
      );
      await _outbox.enqueueLatestLocation({
        'location': {
          'latitude': position.latitude,
          'longitude': position.longitude,
          'accuracy': position.accuracy,
          'source': 'gps',
          'capturedAt': position.timestamp.toUtc().toIso8601String(),
        },
      });
      await _flushOutbox();
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No se pudo enviar GPS: $error')),
      );
    }
  }

  Future<void> _toggleTracking() async {
    if (_tracking) {
      await PoliceBackgroundTracking.stop();
      if (mounted) setState(() => _tracking = false);
      return;
    }
    if (defaultTargetPlatform != TargetPlatform.android) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('El seguimiento en segundo plano requiere implementación iOS específica.')),
      );
      return;
    }
    try {
      if (!await Geolocator.isLocationServiceEnabled()) throw Exception('Active el GPS.');
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) permission = await Geolocator.requestPermission();
      if (permission != LocationPermission.always) {
        await Geolocator.openAppSettings();
        throw Exception('Autorice ubicación «Permitir siempre» para patrullaje.');
      }
      final started = await PoliceBackgroundTracking.start(widget.baseUrl);
      if (!started) throw Exception('No se pudo iniciar el servicio visible de seguimiento.');
      if (mounted) setState(() => _tracking = true);
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Seguimiento no activado: $error')),
      );
    }
  }

  Future<void> _syncTracking() async {
    final running = await PoliceBackgroundTracking.isRunning();
    if (mounted && running != _tracking) setState(() => _tracking = running);
  }

  Future<void> _initNotifications() async {
    try {
      await FirebaseMessaging.instance.requestPermission(alert: true, badge: true, sound: true);
      final token = await FirebaseMessaging.instance.getToken();
      if (token != null) await _registerToken(token);
      _tokenSubscription = FirebaseMessaging.instance.onTokenRefresh.listen(_registerToken);
      _messageSubscription = FirebaseMessaging.onMessage.listen((_) {
        _load(silent: true);
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Nueva comunicación del centro de monitoreo.')),
        );
      });
    } catch (error) {
      debugPrint('Notificaciones pendientes de configuración: $error');
    }
  }

  Future<void> _registerToken(String token) async {
    try {
      await _request('POST', '/api/police/mobile/device-token', body: {
        'fcmToken': token,
        'platform': defaultTargetPlatform == TargetPlatform.iOS ? 'ios' : 'android',
      });
    } catch (error) {
      debugPrint('No se pudo registrar token push: $error');
    }
  }

  Future<void> _connectRealtime() async {
    if (_socket != null || FirebaseAuth.instance.currentUser == null) return;
    try {
      final token = await FirebaseAuth.instance.currentUser!.getIdToken(true);
      if (token == null || token.isEmpty) return;
      final socket = IO.io('${widget.baseUrl}/police', IO.OptionBuilder()
        .setTransports(['websocket'])
        .setAuth({'firebaseIdToken': token})
        .disableAutoConnect()
        .enableReconnection()
        .build());
      _socket = socket;
      socket.onConnect((_) { if (mounted) setState(() => _realtime = true); _load(silent: true); });
      socket.onDisconnect((_) { if (mounted) setState(() => _realtime = false); });
      socket.onConnectError((_) { if (mounted) setState(() => _realtime = false); });
      socket.on('police_assignment_created', (_) {
        _load(silent: true);
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Nueva emergencia asignada al móvil.')),
        );
      });
      socket.on('police_assignment_updated', (_) => _load(silent: true));
      socket.connect();
    } catch (error) {
      debugPrint('Canal en tiempo real no disponible; se mantiene consulta periódica: $error');
    }
  }

  Future<void> _openNavigation(Map<String, dynamic> assignment) async {
    final lat = assignment['latitude'];
    final lon = assignment['longitude'];
    if (lat is! num || lon is! num ||
        !lat.toDouble().isFinite || !lon.toDouble().isFinite ||
        lat < -90 || lat > 90 || lon < -180 || lon > 180) return;
    final uri = Uri.https('www.google.com', '/maps/dir/', {
      'api': '1',
      'destination': '${lat.toString()},${lon.toString()}',
      'travelmode': 'driving',
    });
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  Future<void> _logout() async {
    _refreshTimer?.cancel();
    _socket?.disconnect();
    _socket?.dispose();
    await PoliceBackgroundTracking.stop();
    // No borrar acciones pendientes al cerrar sesión: quedan cifradas y aisladas
    // por servidor/UID para reanudarse solo si vuelve la misma identidad.
    await FirebaseAuth.instance.signOut();
    await const FlutterSecureStorage().delete(key: 'sospy_police_server_url_v1');
    if (mounted) Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const PoliceLogin()), (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('S.O.S.PY · Unidad policial'),
      actions: [
        IconButton(onPressed: () => _load(), icon: const Icon(Icons.refresh)),
        IconButton(onPressed: _logout, icon: const Icon(Icons.logout)),
      ],
    ),
    body: RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (_loading) const LinearProgressIndicator(),
          if (_error != null) Card(child: Padding(
            padding: const EdgeInsets.all(12),
            child: Text(_error!, style: const TextStyle(color: Colors.orangeAccent)),
          )),
          if (_unit != null) Card(child: ListTile(
            leading: const Icon(Icons.local_police, size: 36),
            title: Text('Móvil ${_unit!['unitCode']}'),
            subtitle: Text('${_unit!['department']} · Estado: ${_unit!['status']}'),
            trailing: Text(_realtime ? 'EN VIVO' : 'RESPALDO'),
          )),
          Row(children: [
            Expanded(child: FilledButton.icon(
              onPressed: _sendLocation,
              icon: const Icon(Icons.my_location),
              label: const Text('Enviar GPS'),
            )),
            const SizedBox(width: 8),
            Expanded(child: OutlinedButton.icon(
              onPressed: _toggleTracking,
              icon: Icon(_tracking ? Icons.gps_fixed : Icons.gps_not_fixed),
              label: Text(_tracking ? 'Detener seguimiento' : 'Activar seguimiento'),
            )),
          ]),
          FutureBuilder<int>(
            future: _outbox.pendingCount(),
            builder: (_, snapshot) => Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text('Acciones pendientes: ${snapshot.data ?? 0}'),
            ),
          ),
          const SizedBox(height: 18),
          Text('Emergencias asignadas', style: Theme.of(context).textTheme.titleLarge),
          if (_assignments.isEmpty)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Text('No hay emergencias activas asignadas a este móvil.'),
            ),
          ..._assignments.map((raw) {
            final item = Map<String, dynamic>.from(raw as Map);
            final id = item['id'].toString();
            return Card(
              margin: const EdgeInsets.only(top: 10),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Emergencia ${item['emergency_id']}',
                      style: Theme.of(context).textTheme.titleMedium),
                    Text('Activación: ${item['activated_at'] ?? 'No disponible'}'),
                    Text('Asignación: ${item['status']}'),
                    Text('Emergencia: ${item['emergency_status'] ?? 'No disponible'}'),
                    if (item['latitude'] is num && item['longitude'] is num) ...[
                      const SizedBox(height: 8),
                      if (item['address'] is Map) ...[
                        if ((item['address']['reference'] ?? '').toString().isNotEmpty)
                          Text(item['address']['reference'].toString()),
                        Text('${item['address']['neighborhood'] ?? ''} · ${item['address']['city'] ?? ''}'),
                      ],
                      Text('GPS: ${(item['latitude'] as num).toStringAsFixed(6)}, ${(item['longitude'] as num).toStringAsFixed(6)}'),
                      Text('Precisión: ${item['accuracy'] is num ? (item['accuracy'] as num).round() : 'No disponible'} m'),
                      Text('Calidad: ${item['location_quality'] ?? 'desconocida'}'),
                      Text('Ubicación registrada: ${item['location_captured_at'] ?? 'Sin fecha'}'),
                      OutlinedButton.icon(
                        onPressed: () => _openNavigation(item),
                        icon: const Icon(Icons.navigation),
                        label: const Text('Abrir navegación'),
                      ),
                    ] else
                      const Text('Ubicación del incidente aún no disponible.'),
                    const SizedBox(height: 8),
                    Wrap(spacing: 8, children: [
                      if (item['status'] == 'assigned')
                        OutlinedButton(
                          onPressed: () => _action('/api/police/mobile/assignments/$id/ack'),
                          child: const Text('Confirmar recepción'),
                        ),
                      if (item['status'] == 'assigned')
                        FilledButton(
                          onPressed: () => _action(
                            '/api/police/mobile/assignments/$id/status',
                            method: 'PATCH',
                            body: {'status': 'en_route'},
                          ),
                          child: const Text('En camino'),
                        ),
                      if (item['status'] == 'en_route')
                        FilledButton(
                          onPressed: () => _action(
                            '/api/police/mobile/assignments/$id/status',
                            method: 'PATCH',
                            body: {'status': 'on_scene'},
                          ),
                          child: const Text('En el lugar'),
                        ),
                    ]),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    ),
  );
}
