import 'package:flutter/material.dart';
import 'dart:ui';
import '../theme.dart';
import '../widgets/command_center_background.dart';

class PrivacySecurityScreen extends StatelessWidget {
  const PrivacySecurityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('PRIVACIDAD Y SEGURIDAD'),
        centerTitle: true,
        flexibleSpace: ClipRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(color: Colors.transparent),
          ),
        ),
      ),
      body: CommandCenterBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              _section('DATOS Y UBICACIÓN', 'Información sobre el uso de datos.', [
                _item(Icons.location_on_rounded, 'Ubicación',
                    'La aplicación utiliza permisos de ubicación para las funciones de emergencia. El comportamiento en segundo plano depende de los permisos concedidos y de la configuración del dispositivo.'),
                _item(Icons.history_rounded, 'Historial',
                    'Los eventos pueden conservarse localmente y sincronizarse con los servicios configurados. La protección y retención deben validarse en cada entorno antes del piloto.'),
              ]),
              const SizedBox(height: 24),
              _section('SEGURIDAD DEL DISPOSITIVO', 'Controles disponibles.', [
                _item(Icons.fingerprint_rounded, 'Biometría',
                    'La autenticación biométrica, cuando está habilitada, utiliza el mecanismo seguro del dispositivo para autorizar el acceso local.'),
                _item(Icons.lock_rounded, 'Comunicaciones',
                    'Las conexiones con el servidor deben utilizar HTTPS/WSS. No se declara cifrado de extremo a extremo: esa garantía requiere implementación y verificación específicas.'),
              ]),
              const SizedBox(height: 24),
              _section('PERMISOS', 'Se solicitan según las funciones utilizadas.', [
                _item(Icons.camera_alt_rounded, 'Cámara y micrófono',
                    'Se utilizan únicamente si elegís una modalidad de captura de evidencia y concedés los permisos correspondientes.'),
                _item(Icons.notifications_active_rounded, 'Notificaciones',
                    'Permiten recibir avisos del sistema. La entrega en segundo plano depende de la configuración del dispositivo y del servicio de notificaciones.'),
              ]),
              const SizedBox(height: 24),
              const Text(
                'Antes de habilitar el piloto deben completarse las pruebas de seguridad, almacenamiento, retención, sincronización y permisos en dispositivos reales.',
                style: TextStyle(color: Colors.white54, fontSize: 12, height: 1.5),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _section(String title, String subtitle, List<Widget> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(color: AppTheme.cyan400, fontSize: 12,
            fontWeight: FontWeight.bold, letterSpacing: 2)),
        const SizedBox(height: 4),
        Text(subtitle, style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 13)),
        const SizedBox(height: 16),
        ...items,
      ],
    );
  }

  Widget _item(IconData icon, String title, String description) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.04),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppTheme.cyan400.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: AppTheme.cyan400, size: 20)),
          const SizedBox(width: 16),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
            const SizedBox(height: 4),
            Text(description, style: TextStyle(color: Colors.white.withOpacity(0.65), fontSize: 12, height: 1.4)),
          ])),
        ],
      ),
    );
  }
}
