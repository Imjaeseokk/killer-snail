import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:immortal_snail/widgets/pursuit_panel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:immortal_snail/screens/home/home_screen.dart';
import 'package:immortal_snail/services/location_service.dart';
import 'package:immortal_snail/app/theme.dart';
import 'package:immortal_snail/repositories/snail_repository.dart';
import 'package:immortal_snail/widgets/snail_status.dart';

import 'game_persistence_test.dart' show MemoryStorage;

class FakeLocation implements LocationService {
  int requests = 0;
  @override
  Future<LocationResult> locate({bool requestPermission = false}) async {
    if (requestPermission) requests++;
    return LocationResult(
      requestPermission ? LocationStatus.deniedForever : LocationStatus.denied,
    );
  }

  @override
  Future<bool> openSettings({required bool locationSettings}) async => false;
}

class ReadyLocation implements LocationService {
  @override
  Future<LocationResult> locate({bool requestPermission = false}) async =>
      LocationResult(
        LocationStatus.ready,
        Position(
          latitude: 37.5,
          longitude: 127,
          timestamp: DateTime.now(),
          accuracy: 10,
          altitude: 0,
          altitudeAccuracy: 0,
          heading: 0,
          headingAccuracy: 0,
          speed: 0,
          speedAccuracy: 0,
        ),
      );
  @override
  Future<bool> openSettings({required bool locationSettings}) async => true;
}

void main() {
  testWidgets('pink snail stops animating and shows countdown when frozen', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SnailStatus(frozen: false, freezeRemaining: Duration.zero),
        ),
      ),
    );
    final initialTransform = tester
        .widget<Transform>(find.byKey(const ValueKey('snail-motion')))
        .transform
        .storage
        .toList();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(Image), findsOneWidget);
    final movingTransform = tester
        .widget<Transform>(find.byKey(const ValueKey('snail-motion')))
        .transform
        .storage
        .toList();
    expect(movingTransform, isNot(equals(initialTransform)));

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SnailStatus(
            frozen: true,
            freezeRemaining: Duration(minutes: 9, seconds: 42),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('FROZEN · 9:42'), findsOneWidget);
    expect(find.byIcon(Icons.ac_unit), findsOneWidget);
    final frozenTransform = tester
        .widget<Transform>(find.byKey(const ValueKey('snail-motion')))
        .transform
        .storage
        .toList();
    await tester.pump(const Duration(seconds: 2));
    final stillFrozenTransform = tester
        .widget<Transform>(find.byKey(const ValueKey('snail-motion')))
        .transform
        .storage
        .toList();
    expect(stillFrozenTransform, equals(frozenTransform));
  });

  testWidgets(
    'Home creates from GPS and reopens the same game with GPS denied',
    (tester) async {
      final storage = MemoryStorage();
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark,
          home: HomeScreen(
            locationService: ReadyLocation(),
            repository: SnailRepository(storage),
            enableSnailAnimation: false,
          ),
        ),
      );
      await tester.pumpAndSettle();
      final first = tester.widget<PursuitPanel>(find.byType(PursuitPanel)).game;
      expect(first.state, isNotNull);
      final started = first.state!.startedAt;
      final distance = first.distance!;
      expect(distance, greaterThan(3000000));
      expect(find.text('THE SNAIL IS COMING.'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark,
          home: HomeScreen(
            locationService: FakeLocation(),
            repository: SnailRepository(storage),
            enableSnailAnimation: false,
          ),
        ),
      );
      await tester.pumpAndSettle();
      final reopened = tester
          .widget<PursuitPanel>(find.byType(PursuitPanel))
          .game;
      expect(reopened.state!.startedAt, started);
      expect(reopened.distance, closeTo(distance, 1));
      expect(reopened.usingSavedLocation, isTrue);
      expect(find.text('THE SNAIL IS COMING.'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets('permission CTA, permanent denial and privacy are accessible', (
    tester,
  ) async {
    final service = FakeLocation();
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: HomeScreen(
          locationService: service,
          repository: SnailRepository(MemoryStorage()),
          enableSnailAnimation: false,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(service.requests, 0);
    await tester.ensureVisible(find.text('TRY AGAIN'));
    await tester.tap(find.text('TRY AGAIN'));
    await tester.pumpAndSettle();
    expect(service.requests, 1);
    expect(find.text('OPEN SETTINGS'), findsOneWidget);
    await tester.ensureVisible(find.text('OPEN SETTINGS'));
    await tester.tap(find.text('OPEN SETTINGS'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Open your device or browser settings'),
      findsOneWidget,
    );
    await tester.ensureVisible(find.text('Location & privacy'));
    await tester.tap(find.text('Location & privacy'));
    await tester.pumpAndSettle();
    expect(find.textContaining('saved on this device'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets('narrow large-text screen can scroll without overflow', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: const TextScaler.linear(1.5)),
          child: child!,
        ),
        home: HomeScreen(
          locationService: FakeLocation(),
          repository: SnailRepository(MemoryStorage()),
          enableSnailAnimation: false,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.drag(
      find.byType(SingleChildScrollView).first,
      const Offset(0, -1100),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
