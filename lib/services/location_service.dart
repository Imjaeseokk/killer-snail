import 'dart:async';

import 'package:geolocator/geolocator.dart';

enum LocationStatus {
  idle,
  loading,
  ready,
  denied,
  deniedForever,
  disabled,
  timeout,
  unavailable,
}

class LocationResult {
  const LocationResult(this.status, [this.position]);
  final LocationStatus status;
  final Position? position;
}

abstract interface class LocationService {
  Future<LocationResult> locate({bool requestPermission = false});
  Future<bool> openSettings({required bool locationSettings});
}

/// One foreground fix per request. No streams or background service.
class DeviceLocationService implements LocationService {
  DeviceLocationService({GeolocatorPlatform? platform})
    : _platform = platform ?? GeolocatorPlatform.instance;
  final GeolocatorPlatform _platform;

  @override
  Future<LocationResult> locate({bool requestPermission = false}) async {
    try {
      if (!await _platform.isLocationServiceEnabled()) {
        return const LocationResult(LocationStatus.disabled);
      }
      var permission = await _platform.checkPermission();
      if ((permission == LocationPermission.denied ||
              permission == LocationPermission.unableToDetermine) &&
          requestPermission) {
        permission = await _platform.requestPermission();
      }
      if (permission == LocationPermission.deniedForever) {
        return const LocationResult(LocationStatus.deniedForever);
      }
      if (permission != LocationPermission.always &&
          permission != LocationPermission.whileInUse) {
        return const LocationResult(LocationStatus.denied);
      }
      final position = await _platform
          .getCurrentPosition(
            locationSettings: const LocationSettings(
              accuracy: LocationAccuracy.high,
              timeLimit: Duration(seconds: 25),
            ),
          )
          .timeout(const Duration(seconds: 30));
      if (!position.latitude.isFinite ||
          !position.longitude.isFinite ||
          position.latitude.abs() > 90 ||
          position.longitude.abs() > 180) {
        return const LocationResult(LocationStatus.unavailable);
      }
      return LocationResult(LocationStatus.ready, position);
    } on TimeoutException {
      return const LocationResult(LocationStatus.timeout);
    } on LocationServiceDisabledException {
      return const LocationResult(LocationStatus.disabled);
    } on PermissionDeniedException {
      return const LocationResult(LocationStatus.denied);
    } catch (_) {
      return const LocationResult(LocationStatus.unavailable);
    }
  }

  @override
  Future<bool> openSettings({required bool locationSettings}) async {
    try {
      return locationSettings
          ? await _platform.openLocationSettings()
          : await _platform.openAppSettings();
    } catch (_) {
      return false;
    }
  }
}
