import 'dart:ui';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:intl/intl.dart';
import 'package:latlong2/latlong.dart';

import '../theme.dart';
import '../widgets/command_center_background.dart';
import '../widgets/pulse_marker.dart';

class HistoryDetailScreen extends StatelessWidget {
  const HistoryDetailScreen({super.key, required this.emergencyData});

  final Map<String, dynamic> emergencyData;

  @override
  Widget build(BuildContext context) {
    final status = emergencyData['status']?.toString() ?? 'unknown';
    final resolved = const {
      'cancelled', 'resolved', 'cancelled_by_user', 'resolved_by_user'
    }.contains(status);
    final rawLocation = emergencyData['locationDetails'];
    final location = rawLocation is Map
        ? rawLocation
        : const <String, dynamic>{};
    final geo = emergencyData['initialLocation'];
    final point = geo is GeoPoint
        ? LatLng(geo.latitude, geo.longitude)
        : null;
    final activatedAt = emergencyData['activatedAt'];
    final activated = activatedAt is Timestamp ? activatedAt.toDate() : null;
    final deactivatedAt = emergencyData['deactivatedAt'];
    final deactivated = deactivatedAt is Timestamp ? deactivatedAt.toDate() : null;
    final emergencyId = emergencyData['emergencyId']?.toString();

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('DETALLE DE ALERTA'),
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
              Expanded(
                flex: 4,
                child: Container(
                  margin: const EdgeInsets.all(18),
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: Colors.white12),
                  ),
                  child: point == null
                      ? const Center(
                          child: Text('Ubicación GPS no registrada',
                              style: TextStyle(color: Colors.white60)),
                        )
                      : FlutterMap(
                          options: MapOptions(
                            initialCenter: point,
                            initialZoom: 15,
                            interactionOptions: const InteractionOptions(
                              flags: InteractiveFlag.all,
                            ),
                          ),
                          children: [
                            TileLayer(
                              urlTemplate:
                                  'https://{s}.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}{r}.png',
                              subdomains: const ['a', 'b', 'c', 'd'],
                              retinaMode: RetinaMode.isHighDensity(context),
                            ),
                            MarkerLayer(markers: [
                              Marker(
                                point: point,
                                width: 60,
                                height: 60,
                                child: PulseMarker(
                                  color: resolved ? Colors.greenAccent : AppTheme.red600,
                                ),
                              ),
                            ]),
                          ],
                        ),
                ),
              ),
              Expanded(
                flex: 5,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(22, 4, 22, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _StatusHeader(status: status, resolved: resolved),
                      const SizedBox(height: 22),
                      _Info(
                        title: 'UBICACIÓN DEL INCIDENTE',
                        value: location['street']?.toString() ?? 'Ubicación desconocida',
                        subtitle: [
                          location['neighborhood']?.toString() ?? '',
                          location['city']?.toString() ?? '',
                        ].where((part) => part.isNotEmpty).join(', '),
                        extra: location['referencePoint']?.toString(),
                      ),
                      const Divider(color: Colors.white12, height: 34),
                      const Text('CRONOLOGÍA',
                          style: TextStyle(
                            color: Colors.white54,
                            fontSize: 11,
                            letterSpacing: 2,
                            fontWeight: FontWeight.bold,
                          )),
                      const SizedBox(height: 14),
                      if (emergencyId == null || emergencyId.isEmpty)
                        const Text('No hay identificador para consultar eventos.',
                            style: TextStyle(color: Colors.white54))
                      else
                        _Timeline(
                          emergencyId: emergencyId,
                          emergencyData: emergencyData,
                        ),
                      const Divider(color: Colors.white12, height: 34),
                      _Info(
                        title: 'ID DE SEGUIMIENTO',
                        value: emergencyId ?? 'No disponible',
                        subtitle: 'Origen: ${emergencyData['triggerType'] ?? 'No especificado'}',
                      ),
                      if (activated != null || deactivated != null) ...[
                        const SizedBox(height: 18),
                        _Info(
                          title: 'FECHAS',
                          value: activated == null
                              ? 'Activación no registrada'
                              : DateFormat('dd/MM/yyyy HH:mm').format(activated),
                          subtitle: deactivated == null
                              ? 'Cierre no registrado'
                              : 'Cierre: ${DateFormat('dd/MM/yyyy HH:mm').format(deactivated)}',
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Timeline extends StatelessWidget {
  const _Timeline({required this.emergencyId, required this.emergencyData});
  final String emergencyId;
  final Map<String, dynamic> emergencyData;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('emergency_history')
          .doc(emergencyId)
          .collection('logs')
          .orderBy('timestamp')
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Text('No se pudo cargar la cronología.',
              style: TextStyle(color: Colors.white54));
        }
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Padding(
            padding: EdgeInsets.all(16),
            child: Center(
              child: CircularProgressIndicator(
                  strokeWidth: 2, color: AppTheme.blue400),
            ),
          );
        }

        final events = <Map<String, dynamic>>[];
        void addEvent(dynamic timestamp, String message, String status) {
          if (timestamp is Timestamp) {
            events.add({
              'timestamp': timestamp,
              'message': message,
              'status': status,
            });
          }
        }

        addEvent(emergencyData['activatedAt'], 'Alerta activada', 'activated');
        addEvent(emergencyData['attendingAt'],
            'Centro de comando inició la gestión', 'attending');
        addEvent(emergencyData['deactivatedAt'],
            'Seguimiento finalizado', 'closed');
        for (final doc in snapshot.data?.docs ?? []) {
          events.add(doc.data());
        }
        events.sort((a, b) {
          final aTime = (a['timestamp'] as Timestamp?)?.millisecondsSinceEpoch ?? 0;
          final bTime = (b['timestamp'] as Timestamp?)?.millisecondsSinceEpoch ?? 0;
          return aTime.compareTo(bTime);
        });

        if (events.isEmpty) {
          return const Text('Aún no hay eventos registrados.',
              style: TextStyle(color: Colors.white54));
        }
        return Column(
          children: events.map((event) {
            final timestamp = event['timestamp'];
            final message = event['message']?.toString() ?? 'Actualización';
            final status = event['status']?.toString() ?? '';
            final time = timestamp is Timestamp
                ? DateFormat('HH:mm:ss').format(timestamp.toDate())
                : '--:--';
            final color = status == 'activated'
                ? AppTheme.red600
                : (status == 'resolved' || status == 'cancelled' || status == 'closed')
                    ? Colors.greenAccent
                    : AppTheme.cyan400;
            return Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.circle, size: 10, color: color),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(message,
                        style: const TextStyle(color: Colors.white70)),
                  ),
                  Text(time, style: const TextStyle(color: Colors.white38, fontSize: 11)),
                ],
              ),
            );
          }).toList(),
        );
      },
    );
  }
}

class _StatusHeader extends StatelessWidget {
  const _StatusHeader({required this.status, required this.resolved});
  final String status;
  final bool resolved;

  @override
  Widget build(BuildContext context) {
    final color = resolved ? Colors.greenAccent : AppTheme.red600;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withOpacity(0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(resolved ? Icons.check_circle_outline : Icons.warning_amber_rounded,
              color: color, size: 18),
          const SizedBox(width: 10),
          Text(status.toUpperCase().replaceAll('_', ' '),
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
                letterSpacing: 1,
              )),
        ],
      ),
    );
  }
}

class _Info extends StatelessWidget {
  const _Info({
    required this.title,
    required this.value,
    this.subtitle,
    this.extra,
  });
  final String title;
  final String value;
  final String? subtitle;
  final String? extra;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title,
            style: const TextStyle(
              color: Colors.white54,
              fontSize: 10,
              letterSpacing: 1.5,
              fontWeight: FontWeight.bold,
            )),
        const SizedBox(height: 8),
        Text(value,
            style: const TextStyle(
                color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold)),
        if (subtitle != null && subtitle!.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(subtitle!, style: const TextStyle(color: Colors.white60)),
        ],
        if (extra != null && extra!.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text('Referencia: $extra',
              style: const TextStyle(color: AppTheme.cyan400, fontSize: 12)),
        ],
      ],
    );
  }
}
