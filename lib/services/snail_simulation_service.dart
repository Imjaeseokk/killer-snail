import 'dart:math';

import '../config/game_config.dart';
import '../models/snail_state.dart';
import '../models/geo_point.dart';
import '../utils/geo_utils.dart';

class SnailSimulationService {
  const SnailSimulationService();
  SnailState create({
    required GeoPoint target,
    required DateTime now,
    required Random random,
  }) {
    final meters =
        GameConfig.minimumSpawnDistanceMeters +
        random.nextDouble() *
            (GameConfig.maximumSpawnDistanceMeters -
                GameConfig.minimumSpawnDistanceMeters);
    return SnailState(
      position: GeoUtils.destination(
        target,
        random.nextDouble() * 2 * pi,
        meters,
      ),
      speedMetersPerSecond: GameConfig.snailSpeedMetersPerSecond,
      lastUpdatedAt: now.toUtc(),
    );
  }

  SnailState updatePosition({
    required SnailState snail,
    required GeoPoint target,
    required DateTime now,
  }) {
    now = now.toUtc();
    // Never rewind the watermark: moving the device clock backwards cannot replay time.
    if (!now.isAfter(snail.lastUpdatedAt)) return snail;
    var activeFrom = snail.lastUpdatedAt;
    if (snail.frozenUntil != null && snail.frozenUntil!.isAfter(activeFrom)) {
      activeFrom = snail.frozenUntil!;
    }
    final seconds = now.isAfter(activeFrom)
        ? now.difference(activeFrom).inMicroseconds /
              Duration.microsecondsPerSecond
        : 0.0;
    return snail.moved(
      GeoUtils.toward(
        snail.position,
        target,
        seconds * snail.speedMetersPerSecond,
      ),
      now,
    );
  }

  SnailState freeze({required SnailState snail, required DateTime now}) {
    final at = now.toUtc();
    final effectStartsAt =
        snail.frozenUntil != null && snail.frozenUntil!.isAfter(at)
        ? snail.frozenUntil!
        : at;
    return SnailState(
      position: snail.position,
      speedMetersPerSecond: snail.speedMetersPerSecond,
      lastUpdatedAt: at,
      frozenUntil: effectStartsAt.add(GameConfig.freezeEffectDuration),
      lastFreezeAt: at,
      lastKnockbackAt: snail.lastKnockbackAt,
      lastTeleportAt: snail.lastTeleportAt,
      totalFreezeCount: snail.totalFreezeCount + 1,
      totalKnockbackCount: snail.totalKnockbackCount,
      totalTeleportCount: snail.totalTeleportCount,
    );
  }

  SnailState knockback({
    required SnailState snail,
    required GeoPoint target,
    required DateTime now,
    required double meters,
  }) {
    final at = now.toUtc();
    final awayBearing = GeoUtils.bearing(snail.position, target) + pi;
    return SnailState(
      position: GeoUtils.destination(snail.position, awayBearing, meters),
      speedMetersPerSecond: snail.speedMetersPerSecond,
      lastUpdatedAt: at,
      frozenUntil: snail.frozenUntil,
      lastFreezeAt: snail.lastFreezeAt,
      lastKnockbackAt: at,
      lastTeleportAt: snail.lastTeleportAt,
      totalFreezeCount: snail.totalFreezeCount,
      totalKnockbackCount: snail.totalKnockbackCount + 1,
      totalTeleportCount: snail.totalTeleportCount,
    );
  }

  SnailState teleport({
    required SnailState snail,
    required GeoPoint target,
    required DateTime now,
    required Random random,
  }) {
    final currentDistance = GeoUtils.distance(snail.position, target);
    final minimumDistance =
        currentDistance * GameConfig.minimumTeleportDistanceFactor;
    final maximumPossibleDistance = pi * GeoUtils.earthRadius - 0.001;
    final maximumDistance = min(
      currentDistance * GameConfig.maximumTeleportDistanceFactor,
      maximumPossibleDistance,
    );
    final distance =
        minimumDistance +
        random.nextDouble() * (maximumDistance - minimumDistance);
    final position = GeoUtils.destination(
      target,
      random.nextDouble() * 2 * pi,
      distance,
    );
    return SnailState(
      position: position,
      speedMetersPerSecond: snail.speedMetersPerSecond,
      lastUpdatedAt: now.toUtc(),
      frozenUntil: snail.frozenUntil,
      lastFreezeAt: snail.lastFreezeAt,
      lastKnockbackAt: snail.lastKnockbackAt,
      lastTeleportAt: now.toUtc(),
      totalFreezeCount: snail.totalFreezeCount,
      totalKnockbackCount: snail.totalKnockbackCount,
      totalTeleportCount: snail.totalTeleportCount + 1,
    );
  }
}
