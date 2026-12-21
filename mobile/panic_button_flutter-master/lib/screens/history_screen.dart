import 'dart:ui';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../theme.dart';
import '../widgets/command_center_background.dart';
import 'history_detail_screen.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('HISTORIAL DE ALERTAS'),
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
          child: uid == null
              ? const Center(
                  child: Text('Inicia sesión para consultar tu historial.',
                      style: TextStyle(color: Colors.white70)),
                )
              : StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                  // EmergencyRepository guarda el UID en userId (no en userProfile.uid).
                  stream: FirebaseFirestore.instance
                      .collection('emergency_history')
                      .where('userId', isEqualTo: uid)
                      .orderBy('activatedAt', descending: true)
                      .snapshots(),
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      debugPrint('Error cargando historial: ${snapshot.error}');
                      return const Center(
                        child: Text('No se pudo cargar el historial.',
                            style: TextStyle(color: Colors.white70)),
                      );
                    }
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(
                        child: CircularProgressIndicator(color: AppTheme.blue600),
                      );
                    }
                    final docs = snapshot.data?.docs ?? [];
                    if (docs.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.history_rounded,
                                size: 64, color: Colors.white.withOpacity(0.2)),
                            const SizedBox(height: 16),
                            const Text('NO HAY ALERTAS REGISTRADAS',
                                style: TextStyle(
                                  color: Colors.white54,
                                  letterSpacing: 1.5,
                                  fontWeight: FontWeight.bold,
                                )),
                          ],
                        ),
                      );
                    }
                    return ListView.builder(
                      padding: const EdgeInsets.all(20),
                      itemCount: docs.length,
                      itemBuilder: (context, index) {
                        final doc = docs[index];
                        return _HistoryCard(data: doc.data());
                      },
                    );
                  },
                ),
        ),
      ),
    );
  }
}

class _HistoryCard extends StatelessWidget {
  const _HistoryCard({required this.data});
  final Map<String, dynamic> data;

  @override
  Widget build(BuildContext context) {
    final status = data['status']?.toString() ?? 'unknown';
    final resolved = const {
      'cancelled', 'resolved', 'cancelled_by_user', 'resolved_by_user'
    }.contains(status);
    final timestamp = data['activatedAt'];
    final date = timestamp is Timestamp
        ? DateFormat('dd MMM yyyy • HH:mm').format(timestamp.toDate())
        : 'Fecha no disponible';
    final location = data['locationDetails'];
    final details = location is Map ? location : const <String, dynamic>{};
    final street = details['street']?.toString() ?? 'Ubicación desconocida';
    final city = details['city']?.toString() ?? '';

    return Card(
      color: Colors.white.withOpacity(0.05),
      margin: const EdgeInsets.only(bottom: 14),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: (resolved ? Colors.greenAccent : AppTheme.red600)
              .withOpacity(0.25),
        ),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        leading: CircleAvatar(
          backgroundColor:
              (resolved ? Colors.greenAccent : AppTheme.red600).withOpacity(0.12),
          child: Icon(
            resolved ? Icons.check_circle_outline : Icons.warning_amber_rounded,
            color: resolved ? Colors.greenAccent : AppTheme.red600,
          ),
        ),
        title: Text(
          'ALERTA ${status.toUpperCase().replaceAll('_', ' ')}',
          style: const TextStyle(
              color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(
            [street, city, date].where((value) => value.isNotEmpty).join('\n'),
            style: const TextStyle(color: Colors.white60, height: 1.5),
          ),
        ),
        trailing: const Icon(Icons.chevron_right, color: Colors.white38),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => HistoryDetailScreen(emergencyData: data),
          ),
        ),
      ),
    );
  }
}
