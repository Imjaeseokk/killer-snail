import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../app/theme.dart';
import '../../models/geo_point.dart';
import '../../services/game_controller.dart';
import '../../utils/geo_utils.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({required this.game, super.key});
  final GameController game;

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  static const double _minZoom = 2;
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
    final frozen = widget.game.isFrozen;
    return Scaffold(
      appBar: AppBar(title: const Text('THE PURSUIT MAP')),
      body: FlutterMap(
        options: MapOptions(
          initialCameraFit: CameraFit.bounds(
            bounds: bounds,
            padding: const EdgeInsets.all(56),
          ),
          minZoom: _minZoom,
          maxZoom: 18,
        ),
        children: [
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            userAgentPackageName: 'com.immortalsnail.immortal_snail',
          ),
          PolylineLayer(polylines: _pursuitRoute(snail, user)),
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
                width: 92,
                height: 56,
                child: _SnailMapMarker(frozen: frozen),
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

List<Polyline> _pursuitRoute(GeoPoint snail, GeoPoint user) {
  final distance = GeoUtils.distance(snail, user);
  if (distance == 0) return [];

  final samples = List.generate(25, (index) {
    final point = GeoUtils.toward(snail, user, distance * index / 24);
    return LatLng(point.latitude, point.longitude);
  });
  final segments = <List<LatLng>>[];
  var segment = <LatLng>[samples.first];
  for (final point in samples.skip(1)) {
    final previous = segment.last;
    final jump = point.longitude - previous.longitude;
    if (jump.abs() > 180) {
      final boundary = jump > 0 ? -180.0 : 180.0;
      final unwrappedLongitude = point.longitude + (jump > 0 ? -360 : 360);
      final fraction =
          (boundary - previous.longitude) /
          (unwrappedLongitude - previous.longitude);
      final latitude =
          previous.latitude + (point.latitude - previous.latitude) * fraction;
      segment.add(LatLng(latitude, boundary));
      segments.add(segment);
      segment = <LatLng>[LatLng(latitude, -boundary)];
    }
    segment.add(point);
  }
  segments.add(segment);

  return [
    for (final points in segments)
      if (points.length > 1)
        Polyline(
          points: points,
          strokeWidth: 3,
          pattern: const StrokePattern.dotted(spacingFactor: 2.5),
          color: const Color(0xFFFF789A).withValues(alpha: 0.8),
        ),
  ];
}

class _SnailMapMarker extends StatefulWidget {
  const _SnailMapMarker({required this.frozen});

  final bool frozen;

  @override
  State<_SnailMapMarker> createState() => _SnailMapMarkerState();
}

class _SnailMapMarkerState extends State<_SnailMapMarker>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  );

  @override
  void initState() {
    super.initState();
    if (!widget.frozen) _pulse.repeat();
  }

  @override
  void didUpdateWidget(covariant _SnailMapMarker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.frozen == widget.frozen) return;
    if (widget.frozen) {
      _pulse.stop();
      _pulse.value = 0;
    } else {
      _pulse.repeat();
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.frozen
        ? const Color(0xFF8ED9EA)
        : const Color(0xFFFF789A);
    return Semantics(
      label: widget.frozen ? 'SNAIL frozen' : 'SNAIL approaching',
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.surface.withValues(alpha: 0.92),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.outline),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: 30,
              height: 30,
              child: AnimatedBuilder(
                animation: _pulse,
                builder: (context, _) => Stack(
                  alignment: Alignment.center,
                  children: [
                    if (!widget.frozen)
                      Container(
                        width: 12 + _pulse.value * 18,
                        height: 12 + _pulse.value * 18,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: color.withValues(
                              alpha: (1 - _pulse.value) * 0.7,
                            ),
                            width: 2,
                          ),
                        ),
                      ),
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: color,
                        border: Border.all(color: AppColors.background),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const Text(
              'SNAIL',
              style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700),
            ),
          ],
        ),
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
