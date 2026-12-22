import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

import '../services/config_service.dart';
import '../services/permission_service.dart';
import '../theme.dart';

class PermissionSettingsScreen extends StatefulWidget {
  const PermissionSettingsScreen({super.key});

  @override
  State<PermissionSettingsScreen> createState() =>
      _PermissionSettingsScreenState();
}

class _PermissionSettingsScreenState extends State<PermissionSettingsScreen>
    with WidgetsBindingObserver {
  final PermissionService _permissionService = PermissionService();
  final ConfigService _config = ConfigService();

  Map<String, PermissionStatus> _statuses = {};
  bool _batteryOk = false;
  bool _gpsEnabled = false;
  bool _accessibilityEnabled = false;
  bool _isLoading = true;
  bool _isSavingFirebase = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadStatuses();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _loadStatuses();
    }
  }

  Future<void> _loadStatuses() async {
    if (!mounted) return;
    setState(() => _isLoading = true);
    try {
      final statuses = await _permissionService.checkAllPermissions();
      final battery = await _permissionService.isBatteryOptimizationIgnored();
      final gps = await _permissionService.isLocationServiceEnabled();
      final accessibility =
          await _permissionService.isAccessibilityServiceEnabled();

      if (!mounted) return;
      setState(() {
        _statuses = statuses;
        _batteryOk = battery;
        _gpsEnabled = gps;
        _accessibilityEnabled = accessibility;
      });
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('No se pudo consultar el estado: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _refreshAfterRequest() async {
    await _loadStatuses();
  }

  Future<void> _toggleFirebase(bool enabled) async {
    if (_isSavingFirebase) return;
    setState(() => _isSavingFirebase = true);
    try {
      await _config.setFirebaseEnabled(enabled);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('No se pudo guardar la configuración: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSavingFirebase = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.slate950,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'Estado del Sistema',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            letterSpacing: 1,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded,
              color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Stack(
        children: [
          RefreshIndicator(
            onRefresh: _loadStatuses,
            color: AppTheme.blue400,
            backgroundColor: AppTheme.slate900,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(24),
              children: [
                _buildIntroSection(),
                const SizedBox(height: 28),
                _buildNetworkSection(),
                const SizedBox(height: 28),
                _buildSectionTitle('PERMISOS DEL DISPOSITIVO'),
                _buildPermissionItem(
                  icon: Icons.location_on_rounded,
                  title: 'Ubicación GPS',
                  subtitle: _gpsEnabled
                      ? 'Servicio de ubicación activado.'
                      : 'Activa la ubicación del dispositivo y concede el permiso.',
                  isOk: _gpsEnabled &&
                      (_statuses['location']?.isGranted ?? false),
                  onTap: () async {
                    await _permissionService.requestLocationPermission();
                    await _refreshAfterRequest();
                  },
                ),
                const SizedBox(height: 14),
                _buildPermissionItem(
                  icon: Icons.notifications_active_rounded,
                  title: 'Notificaciones',
                  subtitle: 'Necesarias para recibir avisos de emergencia.',
                  isOk: _statuses['notification']?.isGranted ?? false,
                  onTap: () async {
                    await _permissionService.requestNotificationPermission();
                    await _refreshAfterRequest();
                  },
                ),
                if (_permissionService.supportsAndroidBatteryExemption) ...[
                  const SizedBox(height: 14),
                  _buildPermissionItem(
                    icon: Icons.battery_saver_rounded,
                    title: 'Optimización de batería',
                    subtitle:
                        'Permite que Android mantenga los servicios críticos activos.',
                    isOk: _batteryOk,
                    onTap: () async {
                      await _permissionService
                          .requestBatteryOptimizationExemption();
                      await _refreshAfterRequest();
                    },
                  ),
                ],
                if (_permissionService.supportsPhysicalButtonAccessibility) ...[
                  const SizedBox(height: 14),
                  _buildPermissionItem(
                    icon: Icons.power_settings_new_rounded,
                    title: 'Botones físicos',
                    subtitle:
                        'Abre accesibilidad para configurar el disparo físico SOS.',
                    isOk: _accessibilityEnabled,
                    onTap: () async {
                      await _permissionService.requestAccessibilityPermission();
                      await _refreshAfterRequest();
                    },
                  ),
                ],
                const SizedBox(height: 30),
                _buildBatteryOptimizationGuide(),
              ],
            ),
          ),
          if (_isLoading)
            const Center(
              child: CircularProgressIndicator(color: AppTheme.blue400),
            ),
        ],
      ),
    );
  }

  Widget _buildIntroSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'CONFIGURACIÓN DE SEGURIDAD',
          style: TextStyle(
            color: AppTheme.blue400.withOpacity(0.8),
            fontSize: 12,
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Comprueba que el dispositivo esté preparado para una emergencia.',
          style: TextStyle(
            color: Colors.white.withOpacity(0.65),
            fontSize: 15,
            height: 1.5,
          ),
        ),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Text(
        title,
        style: TextStyle(
          color: AppTheme.blue400.withOpacity(0.8),
          fontSize: 12,
          fontWeight: FontWeight.bold,
          letterSpacing: 2,
        ),
      ),
    );
  }

  Widget _buildNetworkSection() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.03),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: SwitchListTile(
        value: _config.firebaseEnabled,
        onChanged: _isSavingFirebase ? null : _toggleFirebase,
        title: const Text(
          'Conectividad Firebase',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          _config.firebaseEnabled
              ? 'Sincronización en la nube habilitada'
              : 'Modo local habilitado',
          style: TextStyle(
            color: _config.firebaseEnabled
                ? Colors.greenAccent
                : Colors.white60,
            fontSize: 12,
          ),
        ),
        secondary: Icon(
          _config.firebaseEnabled
              ? Icons.cloud_done_rounded
              : Icons.cloud_off_rounded,
          color: _config.firebaseEnabled
              ? Colors.greenAccent
              : Colors.white38,
        ),
        activeThumbColor: Colors.greenAccent,
      ),
    );
  }

  Widget _buildPermissionItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool isOk,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.03),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: (isOk ? Colors.greenAccent : Colors.redAccent)
              .withOpacity(0.12),
        ),
      ),
      child: ListTile(
        onTap: onTap,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: (isOk ? Colors.green : Colors.red).withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(
            icon,
            color: isOk ? Colors.greenAccent : Colors.redAccent,
            size: 24,
          ),
        ),
        title: Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(color: Colors.white.withOpacity(0.55), fontSize: 12),
        ),
        trailing: Text(
          isOk ? 'OK' : 'REVISAR',
          style: TextStyle(
            color: isOk ? Colors.greenAccent : Colors.redAccent,
            fontSize: 10,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildBatteryOptimizationGuide() {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppTheme.blue600.withOpacity(0.05),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppTheme.blue400.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.info_outline_rounded,
                  color: AppTheme.blue400, size: 20),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  'RECOMENDACIÓN PARA ANDROID',
                  style: TextStyle(
                    color: AppTheme.blue400,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            'En los ajustes de batería del dispositivo, configura la app como '
            '“Sin restricciones” si el fabricante limita su actividad en segundo plano.',
            style: TextStyle(
              color: Colors.white.withOpacity(0.7),
              fontSize: 14,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}
