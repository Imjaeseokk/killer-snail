import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:immortal_snail/models/geo_point.dart';
import 'package:immortal_snail/repositories/snail_repository.dart';
import 'package:immortal_snail/services/storage_service.dart';
import 'package:immortal_snail/services/game_controller.dart';
import 'package:immortal_snail/services/snail_simulation_service.dart';
import 'package:immortal_snail/utils/geo_utils.dart';

class MemoryStorage implements StorageService {
  String? data;
  bool failWrite = false;
  @override
  Future<String?> read() async => data;
  @override
  Future<void> write(String value) async {
    if (failWrite) throw const FileSystemException('full');
    data = value;
  }
}

void main() {
  late DateTime now;
  late MemoryStorage storage;
  GameController controller() => GameController(
    SnailRepository(storage),
    clock: () => now,
    random: Random(42),
  );
  setUp(() {
    now = DateTime.utc(2026, 9, 1);
    storage = MemoryStorage();
  });

  test(
    'pause checkpoint saves progress without clearing a storage error',
    () async {
      final game = controller();
      await game.restore();
      await game.target(GeoPoint(0, 0));
      now = now.add(const Duration(hours: 1));
      await game.checkpoint();
      expect(game.state!.snail.lastUpdatedAt, now);
      storage.failWrite = true;
      now = now.add(const Duration(hours: 1));
      await game.checkpoint();
      expect(game.storageError, isTrue);
      await game.checkpoint();
      expect(game.storageError, isTrue);
      game.dispose();
    },
  );

  test('fresh install waits for GPS and commits one snail', () async {
    final game = controller();
    await game.restore();
    expect(game.state, isNull);
    await game.target(GeoPoint(37.5, 127));
    expect(game.state, isNotNull);
    expect(storage.data, isNotNull);
    expect(game.distance!, greaterThanOrEqualTo(3000000));
    game.dispose();
  });
  test('new controller restores seven offline days without GPS', () async {
    final game = controller();
    await game.restore();
    await game.target(GeoPoint(37.5, 127));
    final before = game.distance!;
    final started = game.state!.startedAt;
    game.dispose();
    now = now.add(const Duration(days: 7));
    final reopened = controller();
    await reopened.restore();
    expect(before - reopened.distance!, closeTo(7 * 86400 * 0.024, 0.001));
    expect(reopened.state!.startedAt, started);
    expect(reopened.usingSavedLocation, isTrue);
    expect(reopened.away.inDays, 7);
    reopened.dispose();
  });
  test('offline travel uses old target before switching to new GPS', () async {
    final game = controller();
    await game.restore();
    await game.target(GeoPoint(37.5, 127));
    final initial = game.state!;
    now = now.add(const Duration(days: 3));
    final expected = const SnailSimulationService().updatePosition(
      snail: initial.snail,
      target: initial.user.lastPosition,
      now: now,
    );
    await game.restore();
    await game.target(GeoPoint(35.1, 129));
    expect(
      GeoUtils.distance(game.state!.snail.position, expected.position),
      lessThan(0.001),
    );
    now = now.add(const Duration(hours: 1));
    final next = const SnailSimulationService().updatePosition(
      snail: expected,
      target: GeoPoint(35.1, 129),
      now: now,
    );
    expect(
      GeoUtils.distance(game.current!.snail.position, next.position),
      lessThan(0.001),
    );
    game.dispose();
  });
  test('concurrent refreshes do not double-count elapsed time', () async {
    final game = controller();
    await game.restore();
    await game.target(GeoPoint(0, 0));
    final before = game.distance!;
    now = now.add(const Duration(hours: 1));
    await Future.wait([game.restore(), game.restore(), game.restore()]);
    expect(before - game.distance!, closeTo(86.4, 0.001));
    game.dispose();
  });
  test('corrupt save is preserved and never replaced by GPS', () async {
    storage.data = '{broken';
    final game = controller();
    await game.restore();
    await game.target(GeoPoint(0, 0));
    expect(game.storageError, isTrue);
    expect(game.state, isNull);
    expect(storage.data, '{broken');
    game.dispose();
  });
  test(
    'save failure retains old state and retry applies elapsed time once',
    () async {
      final game = controller();
      await game.restore();
      await game.target(GeoPoint(0, 0));
      final before = storage.data;
      final timestamp = game.state!.snail.lastUpdatedAt;
      now = now.add(const Duration(hours: 1));
      storage.failWrite = true;
      await game.restore();
      expect(game.storageError, isTrue);
      expect(game.state!.snail.lastUpdatedAt, timestamp);
      expect(storage.data, before);
      storage.failWrite = false;
      await game.restore();
      expect(game.storageError, isFalse);
      expect(game.state!.snail.lastUpdatedAt, now);
      game.dispose();
    },
  );
  test('clock rewind preserves watermark and old target', () async {
    final game = controller();
    await game.restore();
    await game.target(GeoPoint(0, 0));
    final timestamp = now;
    now = now.subtract(const Duration(days: 1));
    await game.restore();
    await game.target(GeoPoint(40, 100));
    expect(game.state!.snail.lastUpdatedAt, timestamp);
    expect(game.state!.user.lastPosition.latitude, 0);
    expect(game.clockBehind, isTrue);
    game.dispose();
  });
  test(
    'actual file storage survives recreation and atomic replacement',
    () async {
      final directory = await Directory.systemTemp.createTemp('snail-test-');
      try {
        final store = FileStorageService(directory: () async => directory);
        final game = GameController(
          SnailRepository(store),
          clock: () => now,
          random: Random(42),
        );
        await game.restore();
        await game.target(GeoPoint(0, 0));
        final first = game.state!;
        now = now.add(const Duration(days: 1));
        await game.restore();
        expect(game.storageError, isFalse);
        final disk = await SnailRepository(
          FileStorageService(directory: () async => directory),
        ).load();
        expect(disk!.startedAt, first.startedAt);
        expect(disk.snail.lastUpdatedAt, now);
        expect(
          await File('${directory.path}/snail-state-v1.json.tmp').exists(),
          isFalse,
        );
        game.dispose();
      } finally {
        await directory.delete(recursive: true);
      }
    },
  );
}
