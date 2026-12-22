import 'dart:convert';
import 'dart:ui';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';

import '../services/emergency_notification_service.dart';
import '../services/storage_service.dart';
import '../theme.dart';
import '../widgets/command_center_background.dart';
import '../widgets/glass_toast.dart';

class ContactsScreen extends StatefulWidget {
  const ContactsScreen({super.key});

  @override
  State<ContactsScreen> createState() => _ContactsScreenState();
}

class _ContactsScreenState extends State<ContactsScreen> {
  final StorageService _storage = StorageService();
  final EmergencyNotificationService _notificationService =
      EmergencyNotificationService();

  List<Map<String, dynamic>> _contacts = <Map<String, dynamic>>[];
  bool _isSaving = false;
  bool _isImporting = false;
  final Set<int> _testingContactIndexes = <int>{};

  @override
  void initState() {
    super.initState();
    _loadContacts();
  }

  void _loadContacts() {
    final raw = _storage.contacts;
    if (raw == null || raw.isEmpty) return;

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return;
      final contacts = decoded
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .where((item) => (item['name']?.toString().trim().isNotEmpty ?? false))
          .toList(growable: false);
      if (mounted) setState(() => _contacts = contacts);
    } on FormatException {
      // No se sobrescribe el dato local si el JSON está dañado.
      if (mounted) {
        GlassToast.show(
          context,
          'No se pudieron leer los contactos guardados.',
          color: AppTheme.red600,
        );
      }
    }
  }

  Future<void> _saveContacts() async {
    if (_isSaving) return;
    setState(() => _isSaving = true);
    final snapshot = _contacts
        .map((contact) => Map<String, dynamic>.from(contact))
        .toList(growable: false);

    try {
      await _storage.saveContacts(jsonEncode(snapshot));
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        // El documento puede no existir todavía; el guardado local sigue siendo válido.
        await FirebaseFirestore.instance.collection('users').doc(user.uid).set(
          <String, dynamic>{'contacts': snapshot},
          SetOptions(merge: true),
        );
      }
      if (mounted) {
        GlassToast.show(
          context,
          'Contactos guardados.',
          color: AppTheme.cyan400,
          icon: Icons.check_circle_outline,
        );
      }
    } catch (_) {
      if (mounted) {
        GlassToast.show(
          context,
          'Guardados localmente; no se pudo sincronizar con la nube.',
          color: AppTheme.blue600,
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _importContact() async {
    if (_isImporting) return;
    setState(() => _isImporting = true);
    try {
      final permission = await Permission.contacts.request();
      if (!permission.isGranted) {
        if (mounted) {
          GlassToast.show(
            context,
            'Permiso de contactos denegado.',
            color: AppTheme.red600,
            icon: Icons.contact_page_outlined,
          );
        }
        return;
      }

      final contactId = await FlutterContacts.native.showPicker();
      if (contactId == null) return;
      final contact = await FlutterContacts.get(
        contactId,
        properties: ContactProperties.allProperties,
      );
      if (contact == null) return;

      final name = contact.displayName.trim();
      final phone = contact.phones.isEmpty
          ? ''
          : contact.phones.first.number.trim();
      if (name.isEmpty) return;

      if (_contacts.any((item) =>
          item['name'] == name && item['phone']?.toString() == phone)) {
        if (mounted) {
          GlassToast.show(context, 'Ese contacto ya está agregado.');
        }
        return;
      }

      if (!mounted) return;
      setState(() {
        _contacts.add(<String, dynamic>{
          'name': name,
          'phone': phone,
          'role': 'Contacto de emergencia',
        });
      });
      await _saveContacts();
    } catch (error) {
      if (mounted) {
        GlassToast.show(
          context,
          'No se pudo importar el contacto: $error',
          color: AppTheme.red600,
        );
      }
    } finally {
      if (mounted) setState(() => _isImporting = false);
    }
  }

  Future<void> _addManualContact() async {
    final nameController = TextEditingController();
    final phoneController = TextEditingController();
    final roleController = TextEditingController();

    final result = await showDialog<Map<String, String>>(
      context: context,
      builder: (dialogContext) => BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
        child: AlertDialog(
          backgroundColor: AppTheme.slate900,
          title: const Text(
            'NUEVO CONTACTO',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildDialogInput('Nombre', nameController),
                _buildDialogInput('Teléfono', phoneController),
                _buildDialogInput('Relación', roleController),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('CANCELAR'),
            ),
            ElevatedButton(
              onPressed: () {
                final name = nameController.text.trim();
                final phone = phoneController.text.trim();
                if (name.isEmpty || phone.isEmpty) {
                  GlassToast.show(
                    dialogContext,
                    'Nombre y teléfono son obligatorios.',
                    color: AppTheme.red600,
                  );
                  return;
                }
                Navigator.pop(dialogContext, <String, String>{
                  'name': name,
                  'phone': phone,
                  'role': roleController.text.trim().isEmpty
                      ? 'Contacto de emergencia'
                      : roleController.text.trim(),
                });
              },
              child: const Text('GUARDAR'),
            ),
          ],
        ),
      ),
    );

    nameController.dispose();
    phoneController.dispose();
    roleController.dispose();

    if (result == null || !mounted) return;
    setState(() => _contacts.add(result));
    await _saveContacts();
  }

  Future<void> _removeContact(int index) async {
    final removed = _contacts.removeAt(index);
    setState(() {});
    await _saveContacts();
    if (!mounted) return;
    // La eliminación es local primero; no se restaura silenciosamente si falla la nube.
    if (_contacts.contains(removed)) return;
  }

  Future<void> _sendTestNotice(Map<String, dynamic> contact, int index) async {
    final phone = contact['phone']?.toString().trim() ?? '';
    if (phone.isEmpty) {
      GlassToast.show(
        context,
        'El contacto no tiene un teléfono válido.',
        color: AppTheme.red600,
      );
      return;
    }
    if (_testingContactIndexes.contains(index)) return;

    setState(() => _testingContactIndexes.add(index));
    try {
      final permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        throw StateError('La ubicación no está autorizada.');
      }
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        throw StateError('Activa la ubicación para realizar la prueba.');
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.low,
          timeLimit: Duration(seconds: 8),
        ),
      );
      await _notificationService.notifyContacts(
        contacts: <Map<String, dynamic>>[contact],
        emergencyId: 'TEST_NOTICE_${DateTime.now().millisecondsSinceEpoch}',
        position: position,
        userName: 'PRUEBA DEL SISTEMA',
        isTest: true,
      );

      if (mounted) {
        GlassToast.show(
          context,
          'Solicitud de aviso de prueba procesada. No se envió un SMS.',
          color: AppTheme.cyan400,
          icon: Icons.check_circle_outline,
        );
      }
    } catch (error) {
      if (mounted) {
        GlassToast.show(
          context,
          'Prueba no realizada: $error',
          color: AppTheme.red600,
        );
      }
    } finally {
      if (mounted) setState(() => _testingContactIndexes.remove(index));
    }
  }

  Widget _buildDialogInput(String label, TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Colors.white60),
          enabledBorder: const UnderlineInputBorder(
            borderSide: BorderSide(color: Colors.white24),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('CONTACTOS DE EMERGENCIA'),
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
          child: Column(
            children: [
              Semantics(
                button: true,
                label: 'Importar contacto de la agenda',
                child: GestureDetector(
                  onTap: _isImporting ? null : _importContact,
                  child: _buildImportSection(),
                ),
              ),
              Expanded(
                child: _contacts.isEmpty
                    ? _buildEmptyState()
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        itemCount: _contacts.length,
                        itemBuilder: (context, index) =>
                            _buildContactCard(_contacts[index], index),
                      ),
              ),
              if (_isSaving || _isImporting)
                const Padding(
                  padding: EdgeInsets.all(8),
                  child: LinearProgressIndicator(),
                ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppTheme.blue600,
        onPressed: _addManualContact,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.people_outline,
              color: Colors.white.withOpacity(0.2), size: 64),
          const SizedBox(height: 16),
          Text(
            'No hay contactos guardados',
            style: TextStyle(color: Colors.white.withOpacity(0.5)),
          ),
          const SizedBox(height: 8),
          const Text(
            'Agrega personas de confianza para las notificaciones.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white38, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildImportSection() {
    return Container(
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.blue600.withOpacity(0.2),
            AppTheme.cyan400.withOpacity(0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.blue400.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          const Icon(Icons.download_rounded, color: AppTheme.cyan400, size: 30),
          const SizedBox(width: 16),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Importar contactos',
                    style: TextStyle(
                        color: Colors.white, fontWeight: FontWeight.bold)),
                Text(
                  'Selecciona desde tu agenda telefónica',
                  style: TextStyle(color: Colors.white60, fontSize: 12),
                ),
              ],
            ),
          ),
          const Icon(Icons.arrow_forward_ios, color: Colors.white38, size: 16),
        ],
      ),
    );
  }

  Widget _buildContactCard(Map<String, dynamic> contact, int index) {
    final name = contact['name']?.toString() ?? 'Sin nombre';
    final phone = contact['phone']?.toString() ?? '';
    final testing = _testingContactIndexes.contains(index);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.03),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: ListTile(
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: AppTheme.blue600.withOpacity(0.2),
          child: Text(
            name.isEmpty ? '?' : name.substring(0, 1).toUpperCase(),
            style: const TextStyle(color: AppTheme.cyan400),
          ),
        ),
        title: Text(name,
            style: const TextStyle(
                color: Colors.white, fontWeight: FontWeight.bold)),
        subtitle: Text(
          '${contact['role'] ?? 'Contacto'} • $phone',
          style: TextStyle(color: Colors.white.withOpacity(0.55), fontSize: 12),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: testing
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.notifications_active_outlined,
                      color: AppTheme.blue400, size: 20),
              onPressed:
                  testing ? null : () => _sendTestNotice(contact, index),
              tooltip: 'Probar aviso de notificación (no SMS)',
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline,
                  color: AppTheme.red600, size: 20),
              onPressed: () => _removeContact(index),
              tooltip: 'Eliminar contacto',
            ),
          ],
        ),
      ),
    );
  }
}
