import 'package:flutter/material.dart';

import '../theme.dart';
import '../widgets/command_center_background.dart';
import 'about_screen.dart';
import 'contacts_screen.dart';
import 'history_screen.dart';
import 'permission_settings_screen.dart';
import 'profile_screen.dart';
import 'tracking_settings_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('CONFIGURACIÓN'),
        centerTitle: true,
      ),
      body: CommandCenterBackground(
        isAnimated: false,
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
            children: [
              _sectionHeader('CUENTA Y DATOS'),
              _destination(
                context,
                icon: Icons.person_outline_rounded,
                title: 'Perfil del ciudadano',
                subtitle: 'Consultar y actualizar tus datos',
                destination: const ProfileScreen(),
              ),
              _destination(
                context,
                icon: Icons.contacts_outlined,
                title: 'Contactos de emergencia',
                subtitle: 'Administrar personas de confianza',
                destination: const ContactsScreen(),
              ),
              _destination(
                context,
                icon: Icons.history_rounded,
                title: 'Historial de alertas',
                subtitle: 'Consultar tus emergencias registradas',
                destination: const HistoryScreen(),
              ),
              const SizedBox(height: 24),
              _sectionHeader('DISPOSITIVO Y SEGUIMIENTO'),
              _destination(
                context,
                icon: Icons.verified_user_outlined,
                title: 'Permisos del dispositivo',
                subtitle: 'Revisar ubicación y permisos necesarios',
                destination: const PermissionSettingsScreen(),
              ),
              _destination(
                context,
                icon: Icons.my_location_rounded,
                title: 'Seguimiento GPS',
                subtitle: 'Consultar el estado del seguimiento',
                destination: const TrackingSettingsScreen(),
              ),
              const SizedBox(height: 24),
              _sectionHeader('INFORMACIÓN'),
              _destination(
                context,
                icon: Icons.info_outline_rounded,
                title: 'Acerca de S.O.S.PY',
                subtitle: 'Información de la aplicación',
                destination: const AboutScreen(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 12),
      child: Text(
        title,
        style: const TextStyle(
          color: Colors.white54,
          fontSize: 11,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.5,
        ),
      ),
    );
  }

  Widget _destination(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required Widget destination,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
        leading: Icon(icon, color: AppTheme.cyan400, size: 24),
        title: Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(color: Colors.white60, fontSize: 12),
        ),
        trailing: const Icon(
          Icons.chevron_right_rounded,
          color: Colors.white54,
        ),
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => destination),
          );
        },
      ),
    );
  }
}
