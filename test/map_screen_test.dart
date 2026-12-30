import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:immortal_snail/models/game_state.dart';
import 'package:immortal_snail/models/geo_point.dart';
import 'package:immortal_snail/models/snail_state.dart';
import 'package:immortal_snail/models/user_state.dart';
import 'package:immortal_snail/repositories/snail_repository.dart';
import 'package:immortal_snail/screens/map/map_screen.dart';
import 'package:immortal_snail/services/game_controller.dart';

import 'game_persistence_test.dart' show MemoryStorage;

void main() {
  testWidgets('compact map previews both positions and opens full map', (
    tester,
  ) async {
    final game = GameController(
      SnailRepository(MemoryStorage()),
      clock: () => DateTime.utc(2026, 12, 30),
      random: Random(42),
    );
    await game.restore();
    await game.target(GeoPoint(37.5, 127));
    var opened = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PursuitMapPreview(
            game: game,
            mapLayerOverride: const SizedBox(),
            onTap: () => opened = true,
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.bySemanticsLabel('SNAIL approaching'), findsOneWidget);
    expect(find.bySemanticsLabel('YOU'), findsOneWidget);
    expect(find.byType(PolylineLayer), findsOneWidget);
    final map = tester.widget<FlutterMap>(find.byType(FlutterMap));
    expect(map.options.minZoom, 0);
    expect(map.options.interactionOptions.flags, InteractiveFlag.none);
    await tester.tap(find.byType(PursuitMapPreview));
    expect(opened, isTrue);

    await tester.pumpWidget(const SizedBox());
    game.dispose();
  });

  testWidgets('map shows pixel markers and limits zooming out', (tester) async {
    final game = GameController(
      SnailRepository(MemoryStorage()),
      clock: () => DateTime.utc(2026, 12, 29),
      random: Random(42),
    );
    await game.restore();
    await game.target(GeoPoint(37.5, 127));

    await tester.pumpWidget(
      MaterialApp(
        home: MapScreen(game: game, mapLayerOverride: const SizedBox()),
      ),
    );
    await tester.pump();

    final mapContext = tester.element(find.byType(MarkerLayer));
    final camera = MapCamera.of(mapContext);
    MapController.of(mapContext).move(camera.center, 0);
    await tester.pump();
    expect(MapCamera.of(tester.element(find.byType(MarkerLayer))).zoom, 2);
    expect(find.bySemanticsLabel('SNAIL approaching'), findsOneWidget);
    expect(find.bySemanticsLabel('YOU'), findsOneWidget);
    expect(find.text('SNAIL'), findsNothing);
    expect(find.text('🐌'), findsNothing);
    final route = tester.widget<PolylineLayer>(find.byType(PolylineLayer));
    expect(route.polylines, isNotEmpty);
    for (final line in route.polylines) {
      expect(line.pattern, const StrokePattern.dotted(spacingFactor: 2.5));
      expect(line.points.length, greaterThan(1));
    }

    await tester.pumpWidget(const SizedBox());
    game.dispose();
  });

  testWidgets('pursuit dots take the short route across the date line', (
    tester,
  ) async {
    final now = DateTime.utc(2026, 12, 29);
    final game =
        GameController(SnailRepository(MemoryStorage()), clock: () => now)
          ..state = GameState(
            snail: SnailState(
              position: GeoPoint(0, 175),
              speedMetersPerSecond: 0.024,
              lastUpdatedAt: now,
            ),
            user: UserState(lastPosition: GeoPoint(0, -175)),
            startedAt: now,
          );
    await tester.pumpWidget(
      MaterialApp(
        home: MapScreen(game: game, mapLayerOverride: const SizedBox()),
      ),
    );
    await tester.pump();

    final lines = tester.widget<PolylineLayer>(find.byType(PolylineLayer));
    expect(lines.polylines, hasLength(2));
    for (final line in lines.polylines) {
      for (var i = 1; i < line.points.length; i++) {
        expect(
          (line.points[i].longitude - line.points[i - 1].longitude).abs(),
          lessThan(180),
        );
      }
    }

    await tester.pumpWidget(const SizedBox());
    game.dispose();
  });
}
