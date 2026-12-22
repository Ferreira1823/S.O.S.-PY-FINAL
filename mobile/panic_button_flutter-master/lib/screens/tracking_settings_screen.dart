import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';

import '../services/connectivity_service.dart';
import '../services/home_controller.dart';
import '../services/location_service.dart';
import '../theme.dart';
import '../widgets/command_center_background.dart';
import '../widgets/glass_toast.dart';
import '../widgets/pulse_marker.dart';

/// Vista de seguimiento GPS y estado de una emergencia activa.
class TrackingSettingsScreen extends StatefulWidget {
  const TrackingSettingsScreen({super.key});

  @override
  State<TrackingSettingsScreen> createState() => _TrackingSettingsScreenState();
}

class _TrackingSettingsScreenState extends State<TrackingSettingsScreen> {
  final MapController _mapController = MapController();
  final HomeController _homeController = HomeController();
  final ConnectivityService _connectivity = ConnectivityService();
  final LocationService _locationService = LocationService();

  Position? _currentPosition;
  StreamSubscription<Position>? _positionSubscription;
  StreamSubscription<Map<String, dynamic>>? _statusSubscription;
  bool _isLoading = true;
  String? _locationError;
  String _statusMessage = 'SISTEMA OPERATIVO';
  late bool _isEmergencyActive;

  @override
  void initState() {
    super.initState();
    _isEmergencyActive = _homeController.isActivated;
    _listenToEmergencyStatus();
    _initializeLocation();
  }

  void _listenToEmergencyStatus() {
    _statusSubscription = _connectivity.statusStream.listen((data) {
      if (!mounted) return;
      setState(() {
        _isEmergencyActive = _homeController.isActivated;
        _statusMessage =
            data['message']?.toString() ?? 'Actualización del centro de control';
      });
      GlassToast.show(
        context,
        'ESTADO: $_statusMessage',
        color: _isEmergencyActive ? AppTheme.red600 : AppTheme.cyan400,
        icon: _isEmergencyActive
            ? Icons.warning_amber_rounded
            : Icons.check_circle_outline,
      );
    });
  }

  Future<void> _initializeLocation() async {
    try {
      final position = await _locationService.determinePosition();
      if (!mounted) return;
      setState(() {
        _currentPosition = position;
        _isLoading = false;
        _locationError = null;
      });

      await _positionSubscription?.cancel();
      _positionSubscription = _locationService.watchEmergencyLocation()
          .listen((position) {
        if (!mounted) return;
        setState(() => _currentPosition = position);
      }, onError: (Object error) {
        if (!mounted) return;
        setState(() => _locationError = error.toString());
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _locationError = error.toString();
      });
    }
  }

  @override
  void dispose() {
    _positionSubscription?.cancel();
    _statusSubscription?.cancel();
    _mapController.dispose();
    super.dispose();
  }

  void _centerMap() {
    final position = _currentPosition;
    if (position == null) return;
    _mapController.move(
      LatLng(position.latitude, position.longitude),
      16,
    );
  }

  Future<void> _requestReinforcements() async {
    final emergencyId = _homeController.currentEmergencyId;
    if (emergencyId == null || emergencyId.isEmpty) {
      GlassToast.show(
        context,
        'No hay una emergencia activa para reforzar.',
        color: AppTheme.red600,
        icon: Icons.error_outline,
      );
      return;
    }
    if (!_connectivity.isConnected) {
      GlassToast.show(
        context,
        'Sin conexión: no se pudo enviar la solicitud de refuerzos.',
        color: AppTheme.red600,
        icon: Icons.wifi_off,
      );
      return;
    }
    _connectivity.emit('mobile_reinforcements_request', {
      'emergencyId': emergencyId,
      'message': 'S.O.S - SOLICITANDO REFUERZOS EN EL LUGAR',
    });
    GlassToast.show(
      context,
      'Solicitud de refuerzos enviada.',
      color: AppTheme.blue600,
      icon: Icons.local_police_rounded,
    );
  }

  @override
  Widget build(BuildContext context) {
    final position = _currentPosition;
    final point = position == null
        ? null
        : LatLng(position.latitude, position.longitude);

    return Scaffold(
      extendBodyBehindAppBar: true,
      body: Stack(
        children: [
          if (point != null)
            FlutterMap(
              mapController: _mapController,
              options: MapOptions(initialCenter: point, initialZoom: 15),
              children: [
                TileLayer(
                  urlTemplate:
                      'https://{s}.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}{r}.png',
                  subdomains: const ['a', 'b', 'c', 'd'],
                  retinaMode: RetinaMode.isHighDensity(context),
                ),
                CircleLayer(circles: [
                  CircleMarker(
                    point: point,
                    radius: 100,
                    useRadiusInMeter: true,
                    color: (_isEmergencyActive
                            ? AppTheme.red600
                            : AppTheme.cyan400)
                        .withOpacity(0.1),
                    borderColor: (_isEmergencyActive
                            ? AppTheme.red600
                            : AppTheme.cyan400)
                        .withOpacity(0.3),
                    borderStrokeWidth: 2,
                  ),
                ]),
                MarkerLayer(markers: [
                  Marker(
                    point: point,
                    width: 80,
                    height: 80,
                    child: PulseMarker(
                      color: _isEmergencyActive
                          ? AppTheme.red600
                          : AppTheme.cyan400,
                    ),
                  ),
                ]),
              ],
            )
          else
            CommandCenterBackground(
              child: Center(
                child: _isLoading
                    ? const CircularProgressIndicator(color: AppTheme.cyan400)
                    : Padding(
                        padding: const EdgeInsets.all(28),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.location_off,
                                color: AppTheme.amber400, size: 42),
                            const SizedBox(height: 12),
                            const Text(
                              'UBICACIÓN NO DISPONIBLE',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              _locationError ??
                                  'Verificá el GPS y los permisos de ubicación.',
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: Colors.white70),
                            ),
                            const SizedBox(height: 12),
                            OutlinedButton.icon(
                              onPressed: _initializeLocation,
                              icon: const Icon(Icons.refresh),
                              label: const Text('REINTENTAR'),
                            ),
                          ],
                        ),
                      ),
              ),
            ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 150,
            child: IgnorePointer(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      AppTheme.slate950.withOpacity(0.8),
                      AppTheme.slate950.withOpacity(0),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back_ios_new_rounded,
                          color: Colors.white),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _isEmergencyActive
                            ? 'EMERGENCIA ACTIVA'
                            : 'MAPA EN VIVO',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ),
                    _buildConnectionIndicator(),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 32,
            left: 20,
            right: 20,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                FloatingActionButton.small(
                  heroTag: 'tracking_center_map',
                  onPressed: _centerMap,
                  backgroundColor: Colors.black54,
                  child: const Icon(Icons.my_location, color: Colors.white),
                ),
                const SizedBox(height: 14),
                ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppTheme.slate950.withOpacity(0.82),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: Colors.white24),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _isEmergencyActive
                                ? 'ESTADO DE EMERGENCIA'
                                : 'SEGUIMIENTO GPS',
                            style: const TextStyle(
                              color: AppTheme.cyan400,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            _isEmergencyActive
                                ? _statusMessage.toUpperCase()
                                : point == null
                                    ? 'ESPERANDO UBICACIÓN'
                                    : 'UBICACIÓN ACTUALIZADA',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          if (point != null) ...[
                            const SizedBox(height: 6),
                            Text(
                              'GPS: ${point.latitude.toStringAsFixed(5)}, '
                              '${point.longitude.toStringAsFixed(5)}',
                              style: const TextStyle(
                                  color: Colors.white70, fontSize: 11),
                            ),
                          ],
                          if (_isEmergencyActive) ...[
                            const SizedBox(height: 16),
                            SizedBox(
                              width: double.infinity,
                              height: 54,
                              child: ElevatedButton.icon(
                                onPressed: _requestReinforcements,
                                icon: const Icon(Icons.local_police_rounded),
                                label: const Text('SOLICITAR REFUERZOS'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppTheme.blue600,
                                  foregroundColor: Colors.white,
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            SizedBox(
                              width: double.infinity,
                              height: 54,
                              child: OutlinedButton(
                                onPressed: () =>
                                    _homeController.deactivateEmergency(),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: Colors.white,
                                  side: const BorderSide(color: AppTheme.red600),
                                ),
                                child: const Text('DESACTIVAR ALERTA'),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConnectionIndicator() {
    return StreamBuilder<bool>(
      stream: _connectivity.connectionStream,
      initialData: _connectivity.isConnected,
      builder: (context, snapshot) {
        final connected = snapshot.data ?? false;
        final color = connected ? AppTheme.cyan400 : AppTheme.red600;
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: Colors.black45,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: color),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(connected ? Icons.wifi : Icons.wifi_off,
                  color: color, size: 14),
              const SizedBox(width: 6),
              Text(
                connected ? 'EN LÍNEA' : 'SIN CONEXIÓN',
                style: TextStyle(
                    color: color, fontSize: 10, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        );
      },
    );
  }
}
