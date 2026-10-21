import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../app/theme.dart';
import '../../services/game_controller.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({required this.game, super.key});
  final GameController game;

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final current = widget.game.current;
    if (current == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final user = current.user.lastPosition;
    final snail = current.snail.position;
    final userLatLng = LatLng(user.latitude, user.longitude);
    final snailLatLng = LatLng(snail.latitude, snail.longitude);
    final bounds = LatLngBounds(userLatLng, snailLatLng);
    return Scaffold(
      appBar: AppBar(title: const Text('THE PURSUIT MAP')),
      body: FlutterMap(
        options: MapOptions(
          initialCameraFit: CameraFit.bounds(
            bounds: bounds,
            padding: const EdgeInsets.all(56),
          ),
          minZoom: 1,
          maxZoom: 18,
        ),
        children: [
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            userAgentPackageName: 'com.immortalsnail.immortal_snail',
          ),
          MarkerLayer(
            markers: [
              Marker(
                point: userLatLng,
                width: 92,
                height: 56,
                child: const _MapMarker(icon: '📍', label: 'YOU'),
              ),
              Marker(
                point: snailLatLng,
                width: 110,
                height: 56,
                child: const _MapMarker(icon: '🐌', label: 'SNAIL'),
              ),
            ],
          ),
          RichAttributionWidget(
            attributions: [
              TextSourceAttribution('© OpenStreetMap contributors'),
            ],
          ),
        ],
      ),
    );
  }
}

class _MapMarker extends StatelessWidget {
  const _MapMarker({required this.icon, required this.label});
  final String icon;
  final String label;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: AppColors.surface.withValues(alpha: 0.92),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: AppColors.outline),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(icon, style: const TextStyle(fontSize: 18)),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    ),
  );
}
