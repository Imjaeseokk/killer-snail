import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:immortal_snail/app/theme.dart';
import 'package:immortal_snail/localization/app_copy.dart';
import 'package:immortal_snail/repositories/snail_repository.dart';
import 'package:immortal_snail/screens/home/home_screen.dart';
import 'package:immortal_snail/services/ad_service.dart';

import 'game_persistence_test.dart' show MemoryStorage;
import 'widget_test.dart' show FakeLocation, ReadyLocation;

class TestAds extends AdService {
  int presentations = 0;
  bool earnReward = true;

  @override
  bool get privacyOptionsRequired => false;
  @override
  Future<bool> initialize() async => true;
  @override
  Future<void> preload(String adUnitId) async {}
  @override
  Future<bool> showRewarded(String adUnitId) async {
    presentations++;
    return earnReward;
  }
}

void main() {
  testWidgets('full policy is available with location denied and no UMP menu', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: HomeScreen(
          locationService: FakeLocation(),
          repository: SnailRepository(MemoryStorage()),
          adService: TestAds(),
          enableSnailAnimation: false,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('PRIVACY OPTIONS'), findsNothing);
    await tester.ensureVisible(find.text('PRIVACY POLICY'));
    await tester.tap(find.text('PRIVACY POLICY'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Operator: Jaeseokk'), findsOneWidget);
    expect(find.textContaining('precise area'), findsOneWidget);
    expect(find.textContaining('cannot remotely remove'), findsOneWidget);
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('한국어').last);
    await tester.pumpAndSettle();
    expect(find.textContaining('지원·개인정보 문의'), findsOneWidget);
    expect(find.textContaining('원격 삭제할 수 없습니다'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('cancelled defense never presents an ad or applies a reward', (
    tester,
  ) async {
    final ads = TestAds();
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: HomeScreen(
          locationService: ReadyLocation(),
          repository: SnailRepository(MemoryStorage()),
          adService: ads,
          enableSnailAnimation: false,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text(AppCopy.teleport));
    await tester.tap(find.text(AppCopy.teleport));
    await tester.pumpAndSettle();
    expect(find.textContaining('It may move closer.'), findsOneWidget);
    expect(ads.presentations, 0);
    await tester.tap(find.text('CANCEL'));
    await tester.pumpAndSettle();
    expect(ads.presentations, 0);
    expect(find.text('TELEPORT activated.'), findsNothing);
    await tester.tap(find.text(AppCopy.teleport));
    await tester.pumpAndSettle();
    await tester.tap(find.text('WATCH AD'));
    await tester.pumpAndSettle();
    expect(ads.presentations, 1);
    expect(find.text('TELEPORT activated.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('an ad without a reward leaves Freeze inactive', (tester) async {
    final ads = TestAds()..earnReward = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: HomeScreen(
          locationService: ReadyLocation(),
          repository: SnailRepository(MemoryStorage()),
          adService: ads,
          enableSnailAnimation: false,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text(AppCopy.freeze));
    await tester.tap(find.text(AppCopy.freeze));
    await tester.pumpAndSettle();
    await tester.tap(find.text('WATCH AD'));
    await tester.pumpAndSettle();
    expect(ads.presentations, 1);
    expect(find.text(AppCopy.frozen), findsNothing);
    expect(
      find.text('Ad unavailable or not completed. No action used.'),
      findsOneWidget,
    );
  });
}
