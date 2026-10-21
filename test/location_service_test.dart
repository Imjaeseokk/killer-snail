import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:immortal_snail/services/location_service.dart';
import 'package:immortal_snail/services/location_controller.dart';

class FakePlatform extends GeolocatorPlatform {
  bool enabled = true;
  LocationPermission permission = LocationPermission.denied;
  LocationPermission answer = LocationPermission.whileInUse;
  int requests = 0;
  int fixes = 0;
  Object? error;
  @override
  Future<bool> isLocationServiceEnabled() async => enabled;
  @override
  Future<LocationPermission> checkPermission() async => permission;
  @override
  Future<LocationPermission> requestPermission() async {
    requests++;
    return answer;
  }

  @override
  Future<Position> getCurrentPosition({
    LocationSettings? locationSettings,
  }) async {
    fixes++;
    if (error != null) throw error!;
    return Position(
      latitude: 37.5,
      longitude: 127,
      timestamp: DateTime.utc(2026),
      accuracy: 1500,
      altitude: 0,
      altitudeAccuracy: 0,
      heading: 0,
      headingAccuracy: 0,
      speed: 0,
      speedAccuracy: 0,
    );
  }

  @override
  Future<bool> openAppSettings() async => throw UnsupportedError('web');
}

class PendingService implements LocationService {
  final pending = Completer<LocationResult>();
  int calls = 0;
  @override
  Future<LocationResult> locate({bool requestPermission = false}) {
    calls++;
    return pending.future;
  }

  @override
  Future<bool> openSettings({required bool locationSettings}) async => false;
}

void main() {
  late FakePlatform platform;
  late DeviceLocationService service;
  setUp(() {
    platform = FakePlatform();
    service = DeviceLocationService(platform: platform);
  });
  test(
    'startup checks do not prompt or get a fix without permission',
    () async {
      expect((await service.locate()).status, LocationStatus.denied);
      expect(platform.requests, 0);
      expect(platform.fixes, 0);
    },
  );
  test(
    'explicit consent gets a fix and accepts approximate accuracy',
    () async {
      final result = await service.locate(requestPermission: true);
      expect(result.status, LocationStatus.ready);
      expect(result.position!.accuracy, 1500);
      expect(platform.requests, 1);
    },
  );
  test('denial never reads position', () async {
    platform.answer = LocationPermission.denied;
    expect(
      (await service.locate(requestPermission: true)).status,
      LocationStatus.denied,
    );
    expect(platform.fixes, 0);
  });
  test('permanent denial never re-prompts', () async {
    platform.permission = LocationPermission.deniedForever;
    expect(
      (await service.locate(requestPermission: true)).status,
      LocationStatus.deniedForever,
    );
    expect(platform.requests, 0);
  });
  test('GPS disabled never prompts', () async {
    platform.enabled = false;
    expect(
      (await service.locate(requestPermission: true)).status,
      LocationStatus.disabled,
    );
    expect(platform.requests, 0);
  });
  test('granted permission refreshes without prompting', () async {
    platform.permission = LocationPermission.whileInUse;
    expect((await service.locate()).status, LocationStatus.ready);
    expect(platform.requests, 0);
  });
  test('timeout returns actionable status', () async {
    platform.permission = LocationPermission.whileInUse;
    platform.error = TimeoutException('no fix');
    expect((await service.locate()).status, LocationStatus.timeout);
  });
  test('provider failure is handled without exposing exception text', () async {
    platform.permission = LocationPermission.whileInUse;
    platform.error = StateError('provider');
    expect((await service.locate()).status, LocationStatus.unavailable);
  });
  test('unsupported settings returns false', () async {
    expect(await service.openSettings(locationSettings: false), isFalse);
  });
  test(
    'concurrent lifecycle requests are coalesced and dispose is safe',
    () async {
      final pending = PendingService();
      final controller = LocationController(pending);
      final first = controller.refresh();
      await controller.refresh();
      expect(pending.calls, 1);
      controller.dispose();
      pending.pending.complete(const LocationResult(LocationStatus.denied));
      await first;
    },
  );
}
