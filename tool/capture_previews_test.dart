// Developer-only visual QA. These synthetic widget renders are not Android
// runtime screenshots. Run with PREVIEW_DIR set to an output directory:
// flutter test tool/capture_previews_test.dart
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:immortal_snail/app/theme.dart';
import 'package:immortal_snail/repositories/snail_repository.dart';
import 'package:immortal_snail/screens/home/home_screen.dart';

import '../test/game_persistence_test.dart' show MemoryStorage;
import '../test/release_privacy_test.dart' show TestAds;
import '../test/widget_test.dart' show ReadyLocation;

void main() {
  testWidgets('render current widgets with synthetic state for visual review', (
    tester,
  ) async {
    final output = Platform.environment['PREVIEW_DIR'];
    if (output == null) throw StateError('Set PREVIEW_DIR for visual output.');
    Directory(output).createSync(recursive: true);
    final flutterRoot = Platform.environment['FLUTTER_ROOT'];
    if (flutterRoot == null) throw StateError('Flutter SDK path unavailable.');
    await tester.runAsync(() async {
      for (final font in {
        'sans-serif': 'Roboto-Regular.ttf',
        'MaterialIcons': 'MaterialIcons-Regular.otf',
      }.entries) {
        final loader = FontLoader(font.key)
          ..addFont(
            Future.value(
              ByteData.sublistView(
                File(
                  '$flutterRoot/bin/cache/artifacts/material_fonts/${font.value}',
                ).readAsBytesSync(),
              ),
            ),
          );
        await loader.load();
      }
    });
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final key = GlobalKey();
    await tester.pumpWidget(
      RepaintBoundary(
        key: key,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: AppTheme.dark,
          home: HomeScreen(
            locationService: ReadyLocation(),
            repository: SnailRepository(MemoryStorage()),
            adService: TestAds(),
            enableSnailAnimation: false,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.runAsync(
      () => precacheImage(
        const AssetImage('assets/images/snail_pink.png'),
        key.currentContext!,
      ),
    );
    await tester.pumpAndSettle();
    Future<void> capture(String name) async {
      final boundary =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      await tester.runAsync(() async {
        final image = await boundary.toImage(pixelRatio: 3);
        final data = await image.toByteData(format: ui.ImageByteFormat.png);
        await File('$output/$name.png')
            .writeAsBytes(data!.buffer.asUint8List());
        image.dispose();
      });
    }

    await capture('01-home-widget-preview');
    await tester.ensureVisible(find.text('TELEPORT'));
    await tester.tap(find.text('TELEPORT'));
    await tester.pumpAndSettle();
    await capture('02-ad-disclosure-widget-preview');
    await tester.tap(find.text('CANCEL'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('PRIVACY POLICY'));
    await tester.tap(find.text('PRIVACY POLICY'));
    await tester.pumpAndSettle();
    await capture('03-policy-widget-preview');
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });
}
