import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../services/connectivity_service.dart';
import '../services/permission_service.dart';
import '../services/storage_service.dart';
import '../theme.dart';

/// Resumen del estado de la sesión y de la conectividad del dispositivo.
/// La configuración detallada de permisos vive en su pantalla propia; este
/// componente no navega a una pantalla que todavía no está integrada.
class StatusCard extends StatefulWidget {
  const StatusCard({super.key});

  @override
  State<StatusCard> createState() => _StatusCardState();
}

class _StatusCardState extends State<StatusCard> {
  final _permissionService = PermissionService();
  String _userName = 'Usuario';
  String _userEmail = '';
  bool _permissionsChecked = false;

  @override
  void initState() {
    super.initState();
    _loadStatus();
  }

  Future<void> _loadStatus() async {
    try {
      await _permissionService.checkAllPermissions();
      await _permissionService.isBatteryOptimizationIgnored();
      await _permissionService.isLocationServiceEnabled();

      final profileJson = StorageService().userProfile;
      final user = FirebaseAuth.instance.currentUser;
      var name = 'Usuario';
      var email = user?.email ?? '';

      if (profileJson != null) {
        final decoded = jsonDecode(profileJson);
        if (decoded is Map<String, dynamic>) {
          final savedName = decoded['fullName'];
          final savedEmail = decoded['email'];
          if (savedName is String && savedName.trim().isNotEmpty) {
            name = savedName.trim();
          }
          if (email.isEmpty && savedEmail is String) email = savedEmail;
        }
      }

      if (!mounted) return;
      setState(() {
        _userName = name;
        _userEmail = email;
        _permissionsChecked = true;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _permissionsChecked = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.02),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppTheme.blue400.withValues(alpha: 0.05),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppTheme.blue400.withValues(alpha: 0.1),
                  ),
                ),
                child: const Icon(
                  Icons.radar_rounded,
                  color: AppTheme.blue400,
                  size: 20,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'BIENVENIDO,',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.4),
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.2,
                      ),
                    ),
                    Text(
                      _userName.toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1,
                        fontSize: 15,
                      ),
                    ),
                    if (_userEmail.isNotEmpty)
                      Text(
                        _userEmail,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.45),
                          fontSize: 10,
                        ),
                      ),
                  ],
                ),
              ),
              StreamBuilder<bool>(
                stream: ConnectivityService().connectionStream,
                initialData: ConnectivityService().isConnected,
                builder: (context, snapshot) {
                  final connected = snapshot.data ?? false;
                  return Tooltip(
                    message: connected ? 'Conectado' : 'Sin conexión',
                    child: Container(
                      width: 9,
                      height: 9,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: connected ? Colors.greenAccent : Colors.redAccent,
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Icon(
                _permissionsChecked
                    ? Icons.verified_user_outlined
                    : Icons.hourglass_top_rounded,
                color: AppTheme.blue400,
                size: 16,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _permissionsChecked
                      ? 'COMPROBACIÓN DE PERMISOS REALIZADA'
                      : 'COMPROBANDO ESTADO DEL DISPOSITIVO…',
                  style: const TextStyle(
                    color: AppTheme.blue400,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.7,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
