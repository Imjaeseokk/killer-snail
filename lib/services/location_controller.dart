import 'package:flutter/foundation.dart';

import 'location_service.dart';

class LocationController extends ChangeNotifier {
  LocationController(this.service, {this.beforeLocate, this.afterLocate});
  final LocationService service;
  final Future<void> Function()? beforeLocate;
  final Future<void> Function(LocationResult)? afterLocate;
  LocationResult result = const LocationResult(LocationStatus.idle);
  bool _busy = false;
  bool _disposed = false;

  Future<void> refresh({bool requestPermission = false}) async {
    if (_busy || _disposed) return;
    _busy = true;
    result = const LocationResult(LocationStatus.loading);
    notifyListeners();
    LocationResult next;
    try {
      await beforeLocate?.call();
      if (_disposed) {
        _busy = false;
        return;
      }
      next = await service.locate(requestPermission: requestPermission);
      if (!_disposed) await afterLocate?.call(next);
    } catch (_) {
      next = const LocationResult(LocationStatus.unavailable);
    }
    _busy = false;
    if (_disposed) return;
    result = next;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
