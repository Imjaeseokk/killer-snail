import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_vector_tiles/flutter_map_vector_tiles.dart' as vt;
import 'package:latlong2/latlong.dart';

import '../../models/geo_point.dart';
import '../../services/game_controller.dart';
import '../../utils/geo_utils.dart';

class MapScreen extends StatelessWidget {
  const MapScreen({required this.game, this.mapLayerOverride, super.key});
  final GameController game;

  @visibleForTesting
  final Widget? mapLayerOverride;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('THE PURSUIT MAP')),
    body: PursuitMap(game: game, mapLayerOverride: mapLayerOverride),
  );
}

class PursuitMap extends StatefulWidget {
  const PursuitMap({
    required this.game,
    this.compact = false,
    this.mapLayerOverride,
    super.key,
  });

  final GameController game;
  final bool compact;

  @visibleForTesting
  final Widget? mapLayerOverride;

  @override
  State<PursuitMap> createState() => _PursuitMapState();
}

class PursuitMapPreview extends StatelessWidget {
  const PursuitMapPreview({
    required this.game,
    required this.onTap,
    this.mapLayerOverride,
    super.key,
  });

  final GameController game;
  final VoidCallback onTap;

  @visibleForTesting
  final Widget? mapLayerOverride;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: 'Open pursuit map',
    child: SizedBox(
      width: double.infinity,
      height: 190,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          children: [
            Positioned.fill(
              child: IgnorePointer(
                child: PursuitMap(
                  game: game,
                  compact: true,
                  mapLayerOverride: mapLayerOverride,
                ),
              ),
            ),
            Positioned.fill(
              child: Material(
                color: Colors.transparent,
                child: InkWell(onTap: onTap),
              ),
            ),
            const Positioned(
              right: 12,
              top: 10,
              child: _PreviewLabel('PURSUIT MAP ↗'),
            ),
            const Positioned(
              left: 6,
              bottom: 5,
              child: _PreviewLabel(
                '© OpenMapTiles · © OpenStreetMap · OpenFreeMap',
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _PreviewLabel extends StatelessWidget {
  const _PreviewLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: const Color(0xDD111414),
      borderRadius: BorderRadius.circular(5),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 3),
      child: Text(
        text,
        style: const TextStyle(color: Colors.white, fontSize: 10),
      ),
    ),
  );
}

class _PursuitMapState extends State<PursuitMap> {
  static const double _minZoom = 2;
  static const _styleUrl = 'https://tiles.openfreemap.org/styles/liberty';
  Timer? _ticker;
  vt.Style? _style;
  bool _styleFailed = false;

  @override
  void initState() {
    super.initState();
    if (widget.mapLayerOverride == null) _loadStyle();
    if (!widget.compact) {
      _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) setState(() {});
      });
    }
  }

  Future<void> _loadStyle() async {
    setState(() => _styleFailed = false);
    try {
      final style = await const vt.StyleReader(
        uri: _styleUrl,
        language: 'en',
        headers: {'User-Agent': 'ImmortalSnail/1.0 (com.jason.killersnail)'},
      ).read();
      if (!mounted) {
        style.dispose();
        return;
      }
      setState(() => _style = style);
    } catch (_) {
      if (mounted) setState(() => _styleFailed = true);
    }
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _style?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final current = widget.game.current;
    if (current == null) {
      return const Center(child: CircularProgressIndicator());
    }
    final user = current.user.lastPosition;
    final snail = current.snail.position;
    final userLatLng = LatLng(user.latitude, user.longitude);
    final snailLatLng = LatLng(snail.latitude, snail.longitude);
    final bounds = LatLngBounds(userLatLng, snailLatLng);
    final frozen = widget.game.isFrozen;
    if (widget.mapLayerOverride == null && _style == null) {
      return Center(
        child: _styleFailed
            ? Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Map unavailable.'),
                  TextButton(onPressed: _loadStyle, child: const Text('RETRY')),
                ],
              )
            : widget.compact
            ? const Text('Loading map…')
            : const CircularProgressIndicator(),
      );
    }
    return FlutterMap(
      options: MapOptions(
        initialCameraFit: CameraFit.bounds(
          bounds: bounds,
          padding: EdgeInsets.all(widget.compact ? 40 : 56),
        ),
        minZoom: widget.compact ? 0 : _minZoom,
        maxZoom: 18,
        interactionOptions: InteractionOptions(
          flags: widget.compact ? InteractiveFlag.none : InteractiveFlag.all,
        ),
      ),
      children: [
        if (widget.mapLayerOverride case final layer?)
          layer
        else
          vt.VectorTileLayer(
            theme: _style!.theme,
            tileProviders: _style!.providers,
            rasterSources: _style!.rasterSources,
            sprites: _style!.sprites,
            glyphs: _style!.glyphs,
          ),
        PolylineLayer(polylines: _pursuitRoute(snail, user)),
        MarkerLayer(
          markers: [
            Marker(
              point: userLatLng,
              width: 52,
              height: 52,
              child: const _PixelMapMarker(kind: _MarkerKind.user),
            ),
            Marker(
              point: snailLatLng,
              width: 52,
              height: 52,
              child: _SnailMapMarker(frozen: frozen, animate: !widget.compact),
            ),
          ],
        ),
        if (!widget.compact)
          RichAttributionWidget(
            attributions: [
              TextSourceAttribution(
                '© OpenMapTiles © OpenStreetMap contributors · OpenFreeMap',
              ),
            ],
          ),
      ],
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
  const _SnailMapMarker({required this.frozen, required this.animate});

  final bool frozen;
  final bool animate;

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
    if (!widget.frozen && widget.animate) _pulse.repeat();
  }

  @override
  void didUpdateWidget(covariant _SnailMapMarker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.frozen == widget.frozen &&
        oldWidget.animate == widget.animate) {
      return;
    }
    if (widget.frozen || !widget.animate) {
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
    return AnimatedBuilder(
      animation: _pulse,
      builder: (context, child) => Transform.translate(
        offset: Offset(
          widget.frozen ? 0 : (_pulse.value * 3).floorToDouble(),
          0,
        ),
        child: child,
      ),
      child: _PixelMapMarker(kind: _MarkerKind.snail, frozen: widget.frozen),
    );
  }
}

enum _MarkerKind { user, snail }

class _PixelMapMarker extends StatelessWidget {
  const _PixelMapMarker({required this.kind, this.frozen = false});

  final _MarkerKind kind;
  final bool frozen;

  @override
  Widget build(BuildContext context) => Semantics(
    label: kind == _MarkerKind.user
        ? 'YOU'
        : frozen
        ? 'SNAIL frozen'
        : 'SNAIL approaching',
    image: true,
    child: ExcludeSemantics(
      child: Center(
        child: CustomPaint(
          size: const Size(48, 48),
          painter: _PixelMarkerPainter(kind: kind, frozen: frozen),
        ),
      ),
    ),
  );
}

class _PixelMarkerPainter extends CustomPainter {
  const _PixelMarkerPainter({required this.kind, required this.frozen});

  final _MarkerKind kind;
  final bool frozen;

  static const _snail = [
    '................',
    '..........kk....',
    '.........kppk.k.',
    '.........kppkkp.',
    '.........kppppk.',
    '....kkkkkkppppk.',
    '...ksssssskpppk.',
    '..ksswwsssskppk.',
    '..kswsswssskppk.',
    '..ksswwsssskppk.',
    '..ksssssssskppk.',
    '...kkkkkkkkpppk.',
    '..kpppppppppppk.',
    '.kppppppppppppk.',
    'kppppppppppppppk',
    '.kkkkkkkkkkkkkk.',
  ];

  static const _user = [
    '................',
    '.....kkkkkk.....',
    '....khhhhhhk....',
    '....khhhhhhk....',
    '....khffffhk....',
    '....kffkkffk....',
    '.....kffffk.....',
    '......kkkk......',
    '....kkbbbbkk....',
    '...kbbbbbbbbk...',
    '...kbbbbbbbbk...',
    '...kbbbbbbbbk...',
    '....kbbbbbbk....',
    '.....klllk......',
    '.....kl.kl......',
    '.....kk.kk......',
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final pixels = kind == _MarkerKind.snail ? _snail : _user;
    final pixelSize = size.width / 16;
    final palette = <String, Color>{
      'k': const Color(0xFF20252A),
      'p': frozen ? const Color(0xFF8ED9EA) : const Color(0xFFFF91AF),
      's': frozen ? const Color(0xFF528B9F) : const Color(0xFF7A3E28),
      'w': const Color(0xFFFFE6C7),
      'h': const Color(0xFF3E2925),
      'f': const Color(0xFFFFC9A6),
      'b': const Color(0xFF6BC5F1),
      'l': const Color(0xFF344F82),
    };
    for (var y = 0; y < pixels.length; y++) {
      for (var x = 0; x < pixels[y].length; x++) {
        final color = palette[pixels[y][x]];
        if (color == null) continue;
        canvas.drawRect(
          Rect.fromLTWH(x * pixelSize, y * pixelSize, pixelSize, pixelSize),
          Paint()..color = color,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _PixelMarkerPainter oldDelegate) =>
      oldDelegate.kind != kind || oldDelegate.frozen != frozen;
}
