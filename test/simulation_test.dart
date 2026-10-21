import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:immortal_snail/models/geo_point.dart';
import 'package:immortal_snail/models/snail_state.dart';
import 'package:immortal_snail/services/snail_simulation_service.dart';
import 'package:immortal_snail/utils/geo_utils.dart';
import 'package:immortal_snail/utils/time_utils.dart';

void main() {
  const simulation = SnailSimulationService();
  final start = DateTime.utc(2026, 9, 1);
  final target = GeoPoint(0, 0);
  SnailState snail({DateTime? freeze}) => SnailState(
    position: GeoPoint(0, 40),
    speedMetersPerSecond: 1,
    lastUpdatedAt: start,
    frozenUntil: freeze,
  );

  test('one hour moves exactly speed times 3600 along the sphere', () {
    final initial = snail();
    final after = simulation.updatePosition(
      snail: initial,
      target: target,
      now: start.add(const Duration(hours: 1)),
    );
    expect(
      GeoUtils.distance(initial.position, target) -
          GeoUtils.distance(after.position, target),
      closeTo(3600, 0.001),
    );
  });
  test('freeze blocks all movement before expiry but advances watermark', () {
    final initial = snail(freeze: start.add(const Duration(hours: 2)));
    final now = start.add(const Duration(hours: 1));
    final after = simulation.updatePosition(
      snail: initial,
      target: target,
      now: now,
    );
    expect(GeoUtils.distance(initial.position, after.position), 0);
    expect(after.lastUpdatedAt, now);
  });
  test('only post-freeze portion of elapsed time moves', () {
    final initial = snail(freeze: start.add(const Duration(hours: 2)));
    final after = simulation.updatePosition(
      snail: initial,
      target: target,
      now: start.add(const Duration(hours: 3)),
    );
    expect(
      GeoUtils.distance(initial.position, after.position),
      closeTo(3600, 0.001),
    );
  });
  test('repeated updates and one offline update agree', () {
    final initial = snail(freeze: start.add(const Duration(hours: 2)));
    var stepped = initial;
    for (var i = 1; i <= 240; i++) {
      stepped = simulation.updatePosition(
        snail: stepped,
        target: target,
        now: start.add(Duration(minutes: i)),
      );
    }
    final once = simulation.updatePosition(
      snail: initial,
      target: target,
      now: start.add(const Duration(hours: 4)),
    );
    expect(GeoUtils.distance(stepped.position, once.position), lessThan(0.001));
  });
  test('years of absence clamp at target without overshooting', () {
    final after = simulation.updatePosition(
      snail: snail(),
      target: target,
      now: start.add(const Duration(days: 10000)),
    );
    expect(GeoUtils.distance(after.position, target), 0);
  });
  test('same timestamp and backwards clock do not replay time', () {
    final initial = snail();
    expect(
      identical(
        initial,
        simulation.updatePosition(snail: initial, target: target, now: start),
      ),
      isTrue,
    );
    final back = simulation.updatePosition(
      snail: initial,
      target: target,
      now: start.subtract(const Duration(days: 3)),
    );
    expect(back.lastUpdatedAt, start);
  });
  test('spawn stays 3000 to 6000 km away, including poles and dateline', () {
    for (final point in [
      GeoPoint(90, 180),
      GeoPoint(-90, -180),
      GeoPoint(37.5, 127),
    ]) {
      for (var seed = 0; seed < 100; seed++) {
        final created = simulation.create(
          target: point,
          now: start,
          random: Random(seed),
        );
        expect(
          GeoUtils.distance(point, created.position),
          inInclusiveRange(2999999.99, 6000000.01),
        );
      }
    }
  });
  test(
    'antipodal and dateline movements remain finite and reduce distance',
    () {
      for (final pair in [
        [GeoPoint(0, 0), GeoPoint(0, 180)],
        [GeoPoint(89, 170), GeoPoint(89, -170)],
        [GeoPoint(-30, 179), GeoPoint(-30, -179)],
      ]) {
        final moved = GeoUtils.toward(pair[0], pair[1], 1000);
        expect(
          GeoUtils.distance(moved, pair[1]),
          closeTo(GeoUtils.distance(pair[0], pair[1]) - 1000, 0.01),
        );
      }
    },
  );
  test('invalid JSON coordinates and speed fail validation', () {
    expect(() => GeoPoint(double.nan, 0), throwsFormatException);
    expect(() => GeoPoint(0, 181), throwsFormatException);
    expect(
      () => SnailState(
        position: target,
        speedMetersPerSecond: -1,
        lastUpdatedAt: start,
      ),
      throwsFormatException,
    );
  });
  test('distance and ETA units cover boundaries', () {
    expect(TimeUtils.distance(824), '824 m');
    expect(TimeUtils.distance(12400), '12.4 km');
    expect(TimeUtils.duration(const Duration(hours: 3, minutes: 21)), '3h 21m');
    expect(TimeUtils.duration(Duration.zero), '0m');
  });

  test('defense actions update position, effect, counters, and timestamps', () {
    final initial = snail();
    final frozen = simulation.freeze(
      snail: initial,
      now: start.add(const Duration(days: 1)),
    );
    expect(frozen.frozenUntil, start.add(const Duration(days: 1, minutes: 10)));
    expect(frozen.totalFreezeCount, 1);
    final stackedFreeze = simulation.freeze(
      snail: frozen,
      now: start.add(const Duration(days: 1, minutes: 5)),
    );
    expect(
      stackedFreeze.frozenUntil,
      start.add(const Duration(days: 1, minutes: 20)),
    );
    final knocked = simulation.knockback(
      snail: stackedFreeze,
      target: target,
      now: start.add(const Duration(days: 1, minutes: 1)),
      meters: 100000,
    );
    expect(
      GeoUtils.distance(knocked.position, target),
      greaterThan(GeoUtils.distance(stackedFreeze.position, target)),
    );
    final distanceBeforeTeleport = GeoUtils.distance(knocked.position, target);
    final teleported = simulation.teleport(
      snail: knocked,
      target: target,
      now: start.add(const Duration(days: 1, minutes: 2)),
      random: Random(9),
    );
    final distanceAfterTeleport = GeoUtils.distance(
      teleported.position,
      target,
    );
    expect(
      distanceAfterTeleport,
      inInclusiveRange(
        distanceBeforeTeleport * 0.5,
        distanceBeforeTeleport * 1.5,
      ),
    );
    expect(teleported.totalTeleportCount, 1);
  });
}
