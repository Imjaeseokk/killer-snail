import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../models/game_state.dart';
import '../models/geo_point.dart';
import '../models/user_state.dart';
import '../config/game_config.dart';
import '../repositories/snail_repository.dart';
import '../utils/geo_utils.dart';
import 'snail_simulation_service.dart';

class GameController extends ChangeNotifier {
  GameController(this.repository, {DateTime Function()? clock, Random? random})
    : clock = clock ?? DateTime.now,
      random = random ?? Random();
  final SnailRepository repository;
  final DateTime Function() clock;
  final Random random;
  final simulation = const SnailSimulationService();
  GameState? state;
  bool initialized = false;
  bool storageError = false;
  bool usingSavedLocation = true;
  Duration away = Duration.zero;
  double movedMeters = 0;
  bool _disposed = false;
  Future<void> _tail = Future<void>.value();

  // All load/advance/retarget/save operations share one queue.
  Future<void> _run(Future<void> Function() operation) {
    final next = _tail.then((_) async {
      if (_disposed) return;
      try {
        await operation();
        storageError = false;
      } catch (_) {
        storageError = true;
      }
      if (!_disposed) notifyListeners();
    });
    _tail = next;
    return next;
  }

  GameState _advance(GameState previous, DateTime now) => GameState(
    snail: simulation.updatePosition(
      snail: previous.snail,
      target: previous.user.lastPosition,
      now: now,
    ),
    user: previous.user,
    startedAt: previous.startedAt,
  );

  /// Called before GPS. Works even when location permission is revoked or offline.
  Future<void> restore() => _run(() async {
    final previous = state ?? await repository.load();
    usingSavedLocation = true;
    if (previous != null) {
      final now = clock().toUtc();
      final updated = _advance(previous, now);
      await repository.save(updated);
      away = now.isAfter(previous.snail.lastUpdatedAt)
          ? now.difference(previous.snail.lastUpdatedAt)
          : Duration.zero;
      movedMeters = GeoUtils.distance(
        previous.snail.position,
        updated.snail.position,
      );
      state = updated;
    }
    initialized = true;
  });

  Future<void> target(GeoPoint point) => _run(() async {
    // A failed load must never overwrite the original save with a new snail.
    if (!initialized || storageError) throw StateError('Restore required');
    final now = clock().toUtc();
    final previous = state;
    final advanced = previous == null ? null : _advance(previous, now);
    // A backwards wall clock must not rewrite the target for a future watermark.
    if (advanced != null && now.isBefore(advanced.snail.lastUpdatedAt)) {
      return;
    }
    final updated = GameState(
      snail:
          advanced?.snail ??
          simulation.create(target: point, now: now, random: random),
      user: UserState(lastPosition: point),
      startedAt: previous?.startedAt ?? now,
    );
    await repository.save(updated);
    state = updated;
    usingSavedLocation = false;
  });

  Future<void> checkpoint() => _run(() async {
    if (storageError) throw StateError('Restore required');
    if (!initialized || state == null) return;
    final updated = _advance(state!, clock().toUtc());
    await repository.save(updated);
    state = updated;
  });

  /// UI projection only; no background task and no per-second disk writes.
  GameState? get current =>
      state == null ? null : _advance(state!, clock().toUtc());
  double? get distance {
    final value = current;
    return value == null
        ? null
        : GeoUtils.distance(value.snail.position, value.user.lastPosition);
  }

  Duration? get eta {
    final value = current;
    if (value == null) return null;
    final now = clock().toUtc();
    final frozen = value.snail.frozenUntil;
    final delay = frozen != null && frozen.isAfter(now)
        ? frozen.difference(now)
        : Duration.zero;
    return Duration(
          seconds:
              (GeoUtils.distance(
                        value.snail.position,
                        value.user.lastPosition,
                      ) /
                      value.snail.speedMetersPerSecond)
                  .ceil(),
        ) +
        delay;
  }

  Duration get freezeRemaining {
    final frozenUntil = state?.snail.frozenUntil;
    if (frozenUntil == null) return Duration.zero;
    final remaining = frozenUntil.difference(clock().toUtc());
    return remaining.isNegative ? Duration.zero : remaining;
  }

  bool get isFrozen => freezeRemaining > Duration.zero;

  bool get clockBehind =>
      state != null && clock().toUtc().isBefore(state!.snail.lastUpdatedAt);

  Future<void> freeze() async {
    await _run(() async {
      if (state == null) return;
      final now = clock().toUtc();
      final advanced = _advance(state!, now);
      final updated = GameState(
        snail: simulation.freeze(snail: advanced.snail, now: now),
        user: advanced.user,
        startedAt: advanced.startedAt,
      );
      await repository.save(updated);
      state = updated;
    });
  }

  Future<void> knockback() async {
    await _run(() async {
      if (state == null) return;
      final now = clock().toUtc();
      final advanced = _advance(state!, now);
      final currentDistance = GeoUtils.distance(
        advanced.snail.position,
        advanced.user.lastPosition,
      );
      final fraction =
          GameConfig.minimumKnockbackFraction +
          random.nextDouble() *
              (GameConfig.maximumKnockbackFraction -
                  GameConfig.minimumKnockbackFraction);
      final distance = currentDistance * fraction;
      final updated = GameState(
        snail: simulation.knockback(
          snail: advanced.snail,
          target: advanced.user.lastPosition,
          now: now,
          meters: distance,
        ),
        user: advanced.user,
        startedAt: advanced.startedAt,
      );
      await repository.save(updated);
      state = updated;
    });
  }

  Future<void> teleport() async {
    await _run(() async {
      if (state == null) return;
      final now = clock().toUtc();
      final advanced = _advance(state!, now);
      final updated = GameState(
        snail: simulation.teleport(
          snail: advanced.snail,
          target: advanced.user.lastPosition,
          now: now,
          random: random,
        ),
        user: advanced.user,
        startedAt: advanced.startedAt,
      );
      await repository.save(updated);
      state = updated;
    });
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
