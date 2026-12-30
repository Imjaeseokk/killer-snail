import 'package:flutter/foundation.dart';

abstract final class AdConfig {
  static const androidAppId = 'ca-app-pub-8730645550251210~4875275196';
  static const iosTestAppId = 'ca-app-pub-3940256099942544~1458002511';

  static const _androidFreeze = 'ca-app-pub-8730645550251210/1252308118';
  static const _androidKnockback = 'ca-app-pub-8730645550251210/5711884147';
  static const _androidTeleport = 'ca-app-pub-8730645550251210/1253764386';

  static const _androidTestRewarded = 'ca-app-pub-3940256099942544/5224354917';
  static const _iosTestRewarded = 'ca-app-pub-3940256099942544/1712485313';

  // Debug/profile builds always request Google test ads. Real Android units are
  // selected only by `flutter build ... --release`.
  static String _rewarded(String androidReleaseId) {
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      return _iosTestRewarded;
    }
    return kReleaseMode ? androidReleaseId : _androidTestRewarded;
  }

  static String get freezeRewardedUnitId => _rewarded(_androidFreeze);
  static String get knockbackRewardedUnitId => _rewarded(_androidKnockback);
  static String get teleportRewardedUnitId => _rewarded(_androidTeleport);
}
