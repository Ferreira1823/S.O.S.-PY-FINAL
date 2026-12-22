import 'dart:convert';
import 'dart:io';
import 'dart:ui';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../services/config_service.dart';
import '../services/storage_service.dart';
import '../theme.dart';
import '../widgets/command_center_background.dart';
import '../widgets/glass_toast.dart';

class ProfileScreen extends StatefulWidget {
  final bool isMandatory;

  const ProfileScreen({super.key, this.isMandatory = false});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _nameController = TextEditingController();
  final _documentController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _medicalNotesController = TextEditingController();
  final _storage = StorageService();
  final _picker = ImagePicker();

  bool _useBiometrics = false;
  bool _shareMedical = false;
  bool _saving = false;
  String _bloodType = 'No especificado';
  String? _imagePath;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  void _loadProfile() {
    final rawProfile = _storage.userProfile;
    if (rawProfile != null && rawProfile.isNotEmpty) {
      try {
        final profile = Map<String, dynamic>.from(jsonDecode(rawProfile) as Map);
        _nameController.text = profile['fullName']?.toString() ?? '';
        _documentController.text = profile['dni']?.toString() ?? '';
        _phoneController.text = profile['phone']?.toString() ?? '';
        _bloodType = profile['bloodType']?.toString() ?? 'No especificado';
        _shareMedical = profile['shareMedical'] == true;
        _medicalNotesController.text = profile['medicalNotes']?.toString() ?? '';
        _imagePath = profile['imagePath']?.toString();
      } catch (_) {
        // Un perfil local ilegible no debe impedir completar uno válido.
      }
    }

    _useBiometrics = _storage.useBiometrics;
    if (Firebase.apps.isNotEmpty) {
      _emailController.text = FirebaseAuth.instance.currentUser?.email ?? '';
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _documentController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _medicalNotesController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final image = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1200,
      );
      if (!mounted || image == null) return;
      setState(() => _imagePath = image.path);
    } catch (_) {
      if (mounted) {
        GlassToast.show(context, 'No se pudo seleccionar la imagen.',
            color: AppTheme.red600, icon: Icons.error_outline);
      }
    }
  }

  Future<void> _saveProfile() async {
    if (_saving) return;
    final fullName = _nameController.text.trim();
    if (fullName.isEmpty) {
      GlassToast.show(context, 'Ingresá tu nombre completo.',
          color: AppTheme.red600, icon: Icons.warning_amber_rounded);
      return;
    }

    setState(() => _saving = true);
    final profile = <String, dynamic>{};
    final existingProfile = _storage.userProfile;
    if (existingProfile != null && existingProfile.isNotEmpty) {
      try {
        profile.addAll(
          Map<String, dynamic>.from(jsonDecode(existingProfile) as Map),
        );
      } catch (_) {
        // Se conserva un perfil nuevo si los datos locales anteriores no son legibles.
      }
    }
    profile.addAll({
      'fullName': fullName,
      'dni': _documentController.text.trim(),
      'email': _emailController.text.trim(),
      'phone': _phoneController.text.trim(),
      'bloodType': _bloodType,
      'shareMedical': _shareMedical,
      'imagePath': _imagePath,
    });
    if (_shareMedical && _medicalNotesController.text.trim().isNotEmpty) {
      profile['medicalNotes'] = _medicalNotesController.text.trim();
    } else {
      profile.remove('medicalNotes');
    }

    try {
      // El perfil local se conserva aunque Firestore no esté disponible.
      await _storage.saveUserProfile(jsonEncode(profile));
      await _storage.setUseBiometrics(_useBiometrics);

      var synced = false;
      if (Firebase.apps.isNotEmpty) {
        final user = FirebaseAuth.instance.currentUser;
        if (user != null) {
          profile['uid'] = user.uid;
          await _storage.saveUserProfile(jsonEncode(profile));
          var firebaseEnabled = false;
          try {
            firebaseEnabled = ConfigService().firebaseEnabled;
          } catch (_) {
            firebaseEnabled = false;
          }
          if (firebaseEnabled) {
            try {
              final remoteProfile = Map<String, dynamic>.from(profile)
                ..remove('imagePath'); // Una ruta local no es un recurso remoto.
              if (!_shareMedical) {
                remoteProfile['medicalNotes'] = FieldValue.delete();
              }
              await FirebaseFirestore.instance
                  .collection('users')
                  .doc(user.uid)
                  .set(remoteProfile, SetOptions(merge: true));
              synced = true;
            } catch (_) {
              // El guardado local ya terminó; la sincronización puede reintentarse.
            }
          }
        }
      }

      if (!mounted) return;
      GlassToast.show(
        context,
        synced || !Firebase.apps.isNotEmpty
            ? 'Perfil actualizado correctamente.'
            : 'Perfil guardado en este dispositivo; sincronización pendiente.',
        color: synced || !Firebase.apps.isNotEmpty
            ? Colors.green
            : AppTheme.amber400,
        icon: synced || !Firebase.apps.isNotEmpty
            ? Icons.person_pin_rounded
            : Icons.cloud_off_rounded,
      );

      if (widget.isMandatory) {
        Navigator.of(context).pushReplacementNamed('/home');
      } else {
        Navigator.of(context).maybePop();
      }
    } catch (_) {
      if (mounted) {
        GlassToast.show(context,
            'No se pudo guardar el perfil. Revisá la conexión e intentá nuevamente.',
            color: AppTheme.red600, icon: Icons.error_outline);
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        automaticallyImplyLeading: !widget.isMandatory,
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('MI PERFIL DIGITAL',
            style: TextStyle(
                fontWeight: FontWeight.w900,
                letterSpacing: 2,
                fontSize: 16)),
        centerTitle: true,
        flexibleSpace: ClipRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(color: Colors.transparent),
          ),
        ),
      ),
      body: CommandCenterBackground(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 100, 20, 24),
          children: [
            if (widget.isMandatory) _buildOnboardingMessage(),
            _buildAvatarSection(),
            const SizedBox(height: 32),
            _buildSectionHeader('INFORMACIÓN PERSONAL', Icons.person_outline),
            _buildGlassInput('Nombre completo', _nameController),
            _buildGlassInput('Documento de identidad', _documentController,
                enabled: false),
            _buildGlassInput('Correo electrónico', _emailController,
                enabled: false),
            _buildGlassInput('Teléfono de contacto', _phoneController,
                keyboardType: TextInputType.phone),
            const SizedBox(height: 24),
            _buildSectionHeader(
                'PERFIL MÉDICO OPCIONAL', Icons.medical_services_outlined),
            _buildBloodTypeSelector(),
            _buildGlassInput(
              'Alergias o condiciones (opcional)',
              _medicalNotesController,
              maxLines: 3,
              enabled: _shareMedical,
            ),
            _buildPrivacyToggle(
              'Compartir información médica',
              'Solo se comparte si activás esta opción. Podés desactivarla cuando quieras.',
              _shareMedical,
              (value) => setState(() => _shareMedical = value),
            ),
            const SizedBox(height: 12),
            _buildPrivacyToggle(
              'Usar acceso biométrico',
              'La biometría desbloquea una sesión existente; no guarda tu cédula ni contraseña.',
              _useBiometrics,
              (value) => setState(() => _useBiometrics = value),
            ),
            const SizedBox(height: 32),
            _buildSaveButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildOnboardingMessage() {
    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.blue600.withOpacity(0.1),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppTheme.cyan400.withOpacity(0.3)),
      ),
      child: const Column(
        children: [
          Icon(Icons.info_outline_rounded,
              color: AppTheme.cyan400, size: 32),
          SizedBox(height: 12),
          Text('¡BIENVENIDO AL SISTEMA!',
              style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  letterSpacing: 1)),
          SizedBox(height: 8),
          Text(
            'Completá tus datos básicos. La información médica es opcional y solo se comparte si otorgás tu consentimiento.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.5),
          ),
        ],
      ),
    );
  }

  Widget _buildAvatarSection() {
    final hasLocalImage = _imagePath != null && File(_imagePath!).existsSync();
    return Center(
      child: Column(
        children: [
          GestureDetector(
            onTap: _pickImage,
            child: Stack(
              children: [
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                        colors: [AppTheme.blue600, AppTheme.cyan400]),
                  ),
                  child: CircleAvatar(
                    radius: 50,
                    backgroundColor: AppTheme.slate900,
                    backgroundImage:
                        hasLocalImage ? FileImage(File(_imagePath!)) : null,
                    child: hasLocalImage
                        ? null
                        : const Icon(Icons.person,
                            size: 50, color: Colors.white),
                  ),
                ),
                const Positioned(
                  bottom: 0,
                  right: 0,
                  child: CircleAvatar(
                    radius: 14,
                    backgroundColor: AppTheme.cyan400,
                    child: Icon(Icons.camera_alt,
                        size: 16, color: Colors.black),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Text('MI IDENTIDAD DIGITAL',
              style: TextStyle(
                  color: AppTheme.cyan400,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2)),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16, left: 4),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
                color: AppTheme.cyan400.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8)),
            child: Icon(icon, color: AppTheme.cyan400, size: 16),
          ),
          const SizedBox(width: 12),
          Text(title,
              style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  fontSize: 12,
                  letterSpacing: 1.5)),
        ],
      ),
    );
  }

  Widget _buildGlassInput(
    String label,
    TextEditingController controller, {
    int maxLines = 1,
    bool enabled = true,
    TextInputType? keyboardType,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withOpacity(enabled ? 0.05 : 0.02),
            Colors.white.withOpacity(enabled ? 0.02 : 0.01),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
            color: Colors.white.withOpacity(enabled ? 0.1 : 0.05)),
      ),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        enabled: enabled,
        keyboardType: keyboardType,
        style: TextStyle(color: Colors.white.withOpacity(enabled ? 1 : 0.4)),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(
              color: Colors.white.withOpacity(enabled ? 0.6 : 0.25),
              fontSize: 14),
          contentPadding: const EdgeInsets.all(20),
          border: InputBorder.none,
        ),
      ),
    );
  }

  Widget _buildBloodTypeSelector() {
    const types = [
      'No especificado',
      'A+',
      'A-',
      'B+',
      'B-',
      'O+',
      'O-',
      'AB+',
      'AB-',
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(left: 4, bottom: 8),
          child: Text('TIPO DE SANGRE',
              style: TextStyle(
                  color: Colors.white70,
                  fontSize: 11,
                  fontWeight: FontWeight.bold)),
        ),
        SizedBox(
          height: 50,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: types.length,
            itemBuilder: (context, index) {
              final selected = _bloodType == types[index];
              return GestureDetector(
                onTap: () => setState(() => _bloodType = types[index]),
                child: Container(
                  constraints: const BoxConstraints(minWidth: 60),
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  margin: const EdgeInsets.only(right: 8),
                  decoration: BoxDecoration(
                    color: selected
                        ? AppTheme.blue600.withOpacity(0.3)
                        : Colors.white.withOpacity(0.03),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                        color: selected
                            ? AppTheme.cyan400
                            : Colors.white.withOpacity(0.05)),
                  ),
                  child: Center(
                    child: Text(types[index],
                        style: TextStyle(
                            color: selected
                                ? AppTheme.cyan400
                                : Colors.white54,
                            fontWeight: FontWeight.bold,
                            fontSize: 11)),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildPrivacyToggle(
    String title,
    String subtitle,
    bool value,
    ValueChanged<bool> onChanged,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.02),
          borderRadius: BorderRadius.circular(16)),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.bold)),
                Text(subtitle,
                    style: const TextStyle(
                        color: Colors.white60, fontSize: 11)),
              ],
            ),
          ),
          Switch(
              value: value,
              onChanged: _saving ? null : onChanged,
              activeThumbColor: AppTheme.cyan400),
        ],
      ),
    );
  }

  Widget _buildSaveButton() {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: const LinearGradient(
              colors: [AppTheme.blue600, AppTheme.blue600]),
          boxShadow: [
            BoxShadow(
                color: AppTheme.blue600.withOpacity(0.3),
                blurRadius: 10,
                offset: const Offset(0, 4)),
          ],
        ),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            foregroundColor: Colors.white,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          ),
          onPressed: _saving ? null : _saveProfile,
          child: _saving
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(
                  widget.isMandatory
                      ? 'FINALIZAR Y CONTINUAR'
                      : 'ACTUALIZAR PERFIL',
                  style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                      color: Colors.white),
                ),
        ),
      ),
    );
  }
}