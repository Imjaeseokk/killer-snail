import 'dart:math' as math;

import '../models/geo_point.dart';

abstract final class GeoUtils {
  static const earthRadius = 6371008.8;
  static double _rad(double degrees) => degrees * math.pi / 180;
  static double distance(GeoPoint a, GeoPoint b) {
    final dlat = _rad(b.latitude - a.latitude);
    final dlon = _rad(b.longitude - a.longitude);
    final h =
        math.pow(math.sin(dlat / 2), 2) +
        math.cos(_rad(a.latitude)) *
            math.cos(_rad(b.latitude)) *
            math.pow(math.sin(dlon / 2), 2);
    return 2 * earthRadius * math.asin(math.sqrt(h.clamp(0, 1)));
  }

  static double bearing(GeoPoint a, GeoPoint b) {
    final lat1 = _rad(a.latitude), lat2 = _rad(b.latitude);
    final lon = _rad(b.longitude - a.longitude);
    final y = math.sin(lon) * math.cos(lat2);
    final x =
        math.cos(lat1) * math.sin(lat2) -
        math.sin(lat1) * math.cos(lat2) * math.cos(lon);
    // Antipodal points have many shortest paths: deterministically choose east.
    return x.abs() + y.abs() < 1e-12 ? math.pi / 2 : math.atan2(y, x);
  }

  static GeoPoint destination(GeoPoint start, double bearing, double meters) {
    final angle = meters / earthRadius, lat = _rad(start.latitude);
    final endLat = math.asin(
      (math.sin(lat) * math.cos(angle) +
              math.cos(lat) * math.sin(angle) * math.cos(bearing))
          .clamp(-1, 1),
    );
    final lon =
        _rad(start.longitude) +
        math.atan2(
          math.sin(bearing) * math.sin(angle) * math.cos(lat),
          math.cos(angle) - math.sin(lat) * math.sin(endLat),
        );
    return GeoPoint(
      endLat * 180 / math.pi,
      (lon * 180 / math.pi + 540) % 360 - 180,
    );
  }

  static GeoPoint toward(GeoPoint from, GeoPoint target, double meters) {
    if (meters <= 0) return from;
    if (meters >= distance(from, target)) return target;
    return destination(from, bearing(from, target), meters);
  }
}
