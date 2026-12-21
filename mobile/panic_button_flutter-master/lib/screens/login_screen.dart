import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_background_service/flutter_background_service.dart';

import '../services/auth_service.dart';
import '../services/storage_service.dart';
import '../theme.dart';
import '../widgets/command_center_background.dart';
import '../widgets/glass_toast.dart';
import 'profile_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _ci = TextEditingController();
  final _password = TextEditingController();
  final _auth = AuthService();
  final _storage = StorageService();
  bool _loading = false;
  bool _obscure = true;

  @override
  void dispose() {
    _ci.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    final identifier = _ci.text.trim();
    final password = _password.text;
    if (identifier.isEmpty || password.isEmpty) {
      GlassToast.show(context, 'Ingresa tu cédula y contraseña.',
          icon: Icons.warning_amber_rounded);
      return;
    }
    setState(() => _loading = true);
    try {
      final credential = await _auth.login(identifier, password);
      if (!mounted || credential?.user == null) return;
      await _navigateAfterAuthentication();
    } on FirebaseAuthException catch (error) {
      if (!mounted) return;
      final message = switch (error.code) {
        'user-not-found' => 'No existe una cuenta con esos datos.',
        'wrong-password' || 'invalid-credential' => 'Credenciales incorrectas.',
        'invalid-email' => 'El identificador no es válido.',
        'user-disabled' => 'La cuenta está deshabilitada.',
        'network-request-failed' => 'No hay conexión. Intenta nuevamente.',
        _ => 'No se pudo iniciar sesión. Verifica tus datos.',
      };
      GlassToast.show(context, message,
          color: AppTheme.red600, icon: Icons.lock_outline);
    } catch (error) {
      if (mounted) {
        GlassToast.show(context, error is StateError
            ? error.message.toString()
            : 'No se pudo iniciar sesión. Verifica la configuración y conexión.',
            color: AppTheme.red600, icon: Icons.error_outline);
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _biometric() async {
    if (!_storage.useBiometrics || _loading) return;
    setState(() => _loading = true);
    try {
      final resumed = await _auth.resumeSessionAfterBiometric();
      if (!mounted) return;
      if (resumed) {
        await _navigateAfterAuthentication();
      } else {
        GlassToast.show(context,
            'No hay una sesión activa. Ingresa tu cédula y contraseña.');
      }
    } catch (error) {
      if (mounted) {
        GlassToast.show(context, 'No se pudo desbloquear la sesión.',
            color: AppTheme.red600, icon: Icons.lock_outline);
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _navigateAfterAuthentication() async {
    if (!mounted) return;
    if (_storage.userProfile == null) {
      Navigator.of(context).pushReplacement(MaterialPageRoute(
        builder: (_) => const ProfileScreen(isMandatory: true),
      ));
      return;
    }
    await FlutterBackgroundService().startService();
    if (mounted) Navigator.of(context).pushReplacementNamed('/home');
  }

  Future<void> _forgotPassword() async {
    final ciController = TextEditingController(text: _ci.text.trim());
    final emailController = TextEditingController();
    final formKey = GlobalKey<FormState>();
    final accepted = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppTheme.slate900,
        title: const Text('RECUPERAR CONTRASEÑA'),
        content: Form(
          key: formKey,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Text('Confirma la cédula y el correo asociados a tu cuenta.'),
            const SizedBox(height: 14),
            TextFormField(
              controller: ciController,
              decoration: const InputDecoration(labelText: 'Cédula de identidad'),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Ingresa tu cédula'
                  : null,
            ),
            TextFormField(
              controller: emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(labelText: 'Correo electrónico'),
              validator: (value) => value == null || !value.contains('@')
                  ? 'Ingresa un correo válido'
                  : null,
            ),
          ]),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('CANCELAR'),
          ),
          FilledButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.pop(dialogContext, true);
              }
            },
            child: const Text('CONTINUAR'),
          ),
        ],
      ),
    );
    if (accepted != true) {
      ciController.dispose();
      emailController.dispose();
      return;
    }
    setState(() => _loading = true);
    try {
      await _auth.sendPasswordResetEmail(
        dni: ciController.text.trim(),
        email: emailController.text.trim(),
      );
      if (mounted) {
        GlassToast.show(context, 'Solicitud de recuperación enviada.',
            icon: Icons.mark_email_read_outlined);
      }
    } catch (error) {
      if (mounted) {
        GlassToast.show(context,
            error is FirebaseAuthException && error.code == 'user-not-found'
                ? 'La cédula y el correo no coinciden.'
                : 'No se pudo procesar la recuperación.',
            color: AppTheme.red600, icon: Icons.error_outline);
      }
    } finally {
      ciController.dispose();
      emailController.dispose();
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
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.shield_rounded,
                        color: AppTheme.cyan400, size: 76),
                    const SizedBox(height: 16),
                    const Text('S.O.S. PY',
                        style: TextStyle(color: Colors.white, fontSize: 30,
                            fontWeight: FontWeight.w900, letterSpacing: 3)),
                    const SizedBox(height: 8),
                    const Text('ACCESO CIUDADANO',
                        style: TextStyle(color: AppTheme.cyan400,
                            fontSize: 12, fontWeight: FontWeight.bold,
                            letterSpacing: 2)),
                    const SizedBox(height: 36),
                    TextField(
                      controller: _ci,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      style: const TextStyle(color: Colors.white),
                      decoration: _decoration('Cédula de identidad o correo',
                          Icons.badge_outlined),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: _password,
                      obscureText: _obscure,
                      onSubmitted: (_) => _loading ? null : _login(),
                      style: const TextStyle(color: Colors.white),
                      decoration: _decoration('Contraseña', Icons.lock_outline)
                          .copyWith(
                        suffixIcon: IconButton(
                          onPressed: () => setState(() => _obscure = !_obscure),
                          icon: Icon(_obscure ? Icons.visibility
                              : Icons.visibility_off, color: Colors.white54),
                        ),
                      ),
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: _loading ? null : _forgotPassword,
                        child: const Text('¿Olvidaste tu contraseña?'),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: FilledButton(
                        onPressed: _loading ? null : _login,
                        style: FilledButton.styleFrom(
                            backgroundColor: AppTheme.blue600),
                        child: _loading
                            ? const SizedBox(width: 22, height: 22,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2, color: Colors.white))
                            : const Text('INGRESAR',
                                style: TextStyle(fontWeight: FontWeight.bold,
                                    letterSpacing: 1.5)),
                      ),
                    ),
                    if (_storage.useBiometrics) ...[
                      const SizedBox(height: 20),
                      IconButton(
                        onPressed: _loading ? null : _biometric,
                        icon: const Icon(Icons.fingerprint_rounded,
                            color: AppTheme.cyan400, size: 46),
                        tooltip: 'Desbloquear sesión con biometría',
                      ),
                      const Text('DESBLOQUEAR CON BIOMETRÍA',
                          style: TextStyle(color: Colors.white54,
                              fontSize: 10, letterSpacing: 1)),
                    ],
                    const SizedBox(height: 24),
                    Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                      const Text('¿No tienes cuenta?',
                          style: TextStyle(color: Colors.white60)),
                      TextButton(
                        onPressed: _loading
                            ? null
                            : () => Navigator.pushNamed(context, '/register'),
                        child: const Text('REGÍSTRATE',
                            style: TextStyle(color: AppTheme.cyan400,
                                fontWeight: FontWeight.bold)),
                      ),
                    ]),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _decoration(String label, IconData icon) =>
      InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white60),
        prefixIcon: Icon(icon, color: AppTheme.cyan400),
        filled: true,
        fillColor: Colors.white.withValues(alpha: .05),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: .12)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppTheme.cyan400),
        ),
      );
}
