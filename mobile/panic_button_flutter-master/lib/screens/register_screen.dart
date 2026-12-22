import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:permission_handler/permission_handler.dart';

import '../services/auth_service.dart';
import '../theme.dart';
import '../widgets/command_center_background.dart';
import '../widgets/glass_toast.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _ci = TextEditingController();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _emergencyName = TextEditingController();
  final _emergencyPhone = TextEditingController();
  final _password = TextEditingController();
  final _confirmPassword = TextEditingController();
  final _auth = AuthService();

  bool _loading = false;
  bool _lookingUp = false;
  bool _obscurePassword = true;

  String _cleanCi(String value) =>
      value.replaceAll('.', '').replaceAll(RegExp(r'\s+'), '');
  String? _required(String? value) =>
      value == null || value.trim().isEmpty ? 'Campo requerido' : null;

  @override
  void dispose() {
    _ci.dispose();
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _emergencyName.dispose();
    _emergencyPhone.dispose();
    _password.dispose();
    _confirmPassword.dispose();
    super.dispose();
  }

  Future<void> _lookupCitizen() async {
    final ci = _cleanCi(_ci.text);
    if (ci.isEmpty) {
      GlassToast.show(context, 'Ingrese la cédula para consultar.',
          icon: Icons.info_outline);
      return;
    }
    setState(() => _lookingUp = true);
    try {
      final result = await _auth.lookupCitizen(ci);
      if (!mounted) return;
      if (result != null && result['fullName'] != null) {
        _name.text = result['fullName'].toString();
        GlassToast.show(context, 'Datos encontrados. Verifique el nombre.',
            icon: Icons.person_search_rounded, color: AppTheme.blue600);
      } else {
        GlassToast.show(context,
            'No se encontraron datos. Puede completar el nombre manualmente.',
            icon: Icons.person_off_rounded, color: Colors.orange);
      }
    } catch (_) {
      if (mounted) {
        GlassToast.show(context, 'No fue posible consultar la cédula.',
            icon: Icons.error_outline, color: AppTheme.red600);
      }
    } finally {
      if (mounted) setState(() => _lookingUp = false);
    }
  }

  Future<void> _pickEmergencyContact() async {
    try {
      if (!(await Permission.contacts.request()).isGranted) {
        if (mounted) {
          GlassToast.show(context, 'Permiso de contactos denegado.',
              icon: Icons.contact_page_outlined, color: AppTheme.red600);
        }
        return;
      }
      final id = await FlutterContacts.native.showPicker();
      if (id == null) return;
      final contact = await FlutterContacts.get(
        id, properties: ContactProperties.allProperties);
      if (contact == null || !mounted) return;
      setState(() {
        _emergencyName.text = contact.displayName;
        _emergencyPhone.text =
            contact.phones.isNotEmpty ? contact.phones.first.number : '';
      });
    } catch (_) {
      if (mounted) {
        GlassToast.show(context, 'No se pudo importar el contacto.',
            icon: Icons.error_outline, color: AppTheme.red600);
      }
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await _auth.register(
        ci: _cleanCi(_ci.text),
        fullName: _name.text.trim(),
        email: _email.text.trim(),
        phone: _phone.text.trim(),
        emergencyName: _emergencyName.text.trim(),
        emergencyPhone: _emergencyPhone.text.trim(),
        password: _password.text,
      );
      if (!mounted) return;
      GlassToast.show(context, 'Registro exitoso.',
          icon: Icons.check_circle_outline, color: Colors.green);
      Navigator.of(context).pushNamedAndRemoveUntil('/home', (route) => false);
    } on FirebaseAuthException catch (error) {
      if (!mounted) return;
      String message;
      switch (error.code) {
        case 'email-already-in-use':
          message = 'El correo ya está registrado.';
          break;
        case 'weak-password':
          message = 'La contraseña es demasiado débil.';
          break;
        case 'invalid-email':
          message = 'El correo electrónico no es válido.';
          break;
        case 'configuration-not-found':
          message = 'La configuración de Firebase está incompleta.';
          break;
        default:
          message = 'No se pudo completar el registro (' + error.code + ').';
      }
      GlassToast.show(context, message,
          icon: Icons.error_outline, color: AppTheme.red600);
    } catch (error) {
      if (!mounted) return;
      final message = error.toString().contains('dni-already-in-use')
          ? 'Esta cédula ya se encuentra registrada.'
          : 'No se pudo completar el registro. Verifique los datos e intente nuevamente.';
      GlassToast.show(context, message,
          icon: Icons.error_outline, color: AppTheme.red600);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CommandCenterBackground(
        isAnimated: false,
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
              child: Form(
                key: _formKey,
                child: Column(children: [
                  Row(children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back_ios_new_rounded,
                          color: Colors.white)),
                    const Expanded(
                      child: Text('REGISTRO DE CIUDADANO',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppTheme.cyan400,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.5))),
                    const SizedBox(width: 48),
                  ]),
                  const SizedBox(height: 28),
                  _section('INFORMACIÓN PERSONAL'),
                  _field('Cédula de Identidad', _ci, Icons.badge_outlined,
                      keyboard: TextInputType.number,
                      validator: (value) {
                    final clean = _cleanCi(value ?? '');
                    if (clean.isEmpty) return 'La cédula es obligatoria';
                    if (!RegExp(r'^\d{5,12}$').hasMatch(clean)) {
                      return 'Ingrese una cédula válida, solo números';
                    }
                    return null;
                  }, suffix: _lookingUp
                          ? const SizedBox(width: 20, height: 20,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2, color: AppTheme.cyan400))
                          : IconButton(onPressed: _lookupCitizen,
                              icon: const Icon(Icons.search,
                                  color: AppTheme.cyan400))),
                  _field('Nombre completo', _name, Icons.person_outline,
                      validator: _required),
                  _field('Correo electrónico', _email, Icons.email_outlined,
                      keyboard: TextInputType.emailAddress,
                      validator: (value) {
                    final email = (value ?? '').trim();
                    if (email.isEmpty) return 'El correo es obligatorio';
                    if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$')
                        .hasMatch(email)) return 'Formato de correo inválido';
                    return null;
                  }),
                  _field('Teléfono', _phone, Icons.phone_android_outlined,
                      keyboard: TextInputType.phone, validator: _required),
                  const SizedBox(height: 20),
                  Row(children: [
                    Expanded(child: _section('CONTACTO DE EMERGENCIA')),
                    TextButton.icon(
                      onPressed: _pickEmergencyContact,
                      icon: const Icon(Icons.import_contacts,
                          color: AppTheme.blue400, size: 17),
                      label: const Text('IMPORTAR',
                          style: TextStyle(color: AppTheme.blue400))),
                  ]),
                  _field('Nombre del contacto', _emergencyName,
                      Icons.contact_emergency_outlined, validator: _required),
                  _field('Teléfono del contacto', _emergencyPhone,
                      Icons.phone_callback_rounded,
                      keyboard: TextInputType.phone, validator: _required),
                  const SizedBox(height: 20),
                  _section('SEGURIDAD'),
                  _field('Contraseña', _password, Icons.lock_outline,
                      obscure: _obscurePassword,
                      validator: (value) => (value?.length ?? 0) < 6
                          ? 'Mínimo 6 caracteres' : null,
                      suffix: IconButton(
                        onPressed: () => setState(
                            () => _obscurePassword = !_obscurePassword),
                        icon: Icon(_obscurePassword
                            ? Icons.visibility_off : Icons.visibility,
                            color: Colors.white54))),
                  _field('Confirmar contraseña', _confirmPassword,
                      Icons.lock_reset, obscure: _obscurePassword,
                      validator: (value) => value != _password.text
                          ? 'Las contraseñas no coinciden' : null),
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: _loading ? null : _submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.blue600,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16))),
                      child: _loading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text('REGISTRARSE AHORA',
                              style: TextStyle(color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1.5)))),
                ]),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _section(String title) => Align(
        alignment: Alignment.centerLeft,
        child: Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 12),
          child: Text(title,
              style: TextStyle(color: Colors.white.withValues(alpha: 0.55),
                  fontSize: 11, fontWeight: FontWeight.bold,
                  letterSpacing: 1.3))));

  Widget _field(String hint, TextEditingController controller, IconData icon, {
    String? Function(String?)? validator,
    TextInputType keyboard = TextInputType.text,
    bool obscure = false,
    Widget? suffix,
  }) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: TextFormField(
          controller: controller,
          validator: validator,
          keyboardType: keyboard,
          obscureText: obscure,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(
                color: Colors.white.withValues(alpha: 0.45), fontSize: 14),
            prefixIcon: Icon(icon, color: AppTheme.cyan400, size: 20),
            suffixIcon: suffix,
            filled: true,
            fillColor: Colors.white.withValues(alpha: 0.05),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(
                  color: Colors.white.withValues(alpha: 0.12))),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(
                  color: Colors.white.withValues(alpha: 0.12))),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(
                  color: AppTheme.cyan400, width: 1))),
        ),
      );
}
