import 'dart:async';

import 'package:google_mobile_ads/google_mobile_ads.dart';

class AdService {
  final Map<String, RewardedAd> _ads = {};
  final Set<String> _loading = {};
  Future<bool>? _initializing;
  bool _ready = false;
  bool _privacyOptionsRequired = false;

  bool get ready => _ready;
  bool get privacyOptionsRequired => _privacyOptionsRequired;

  Future<bool> initialize() async {
    if (_ready) return true;
    final running = _initializing;
    if (running != null) return running;
    final next = _initialize();
    _initializing = next;
    try {
      return await next;
    } finally {
      _initializing = null;
    }
  }

  Future<bool> _initialize() async {
    await _updateConsentInformation();
    try {
      _privacyOptionsRequired =
          await ConsentInformation.instance
              .getPrivacyOptionsRequirementStatus() ==
          PrivacyOptionsRequirementStatus.required;
      if (!await ConsentInformation.instance.canRequestAds()) return false;
      await MobileAds.instance.initialize();
      _ready = true;
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> _updateConsentInformation() async {
    final completed = Completer<void>();
    try {
      ConsentInformation.instance.requestConsentInfoUpdate(
        ConsentRequestParameters(),
        () {
          ConsentForm.loadAndShowConsentFormIfRequired((_) {
            if (!completed.isCompleted) completed.complete();
          });
        },
        (_) {
          if (!completed.isCompleted) completed.complete();
        },
      );
    } catch (_) {
      if (!completed.isCompleted) completed.complete();
    }
    await completed.future;
  }

  Future<bool> showPrivacyOptions() async {
    if (!_privacyOptionsRequired) return true;
    final completed = Completer<bool>();
    try {
      ConsentForm.showPrivacyOptionsForm((error) {
        if (!completed.isCompleted) completed.complete(error == null);
      });
    } catch (_) {
      if (!completed.isCompleted) completed.complete(false);
    }
    final shown = await completed.future;
    try {
      _privacyOptionsRequired =
          await ConsentInformation.instance
              .getPrivacyOptionsRequirementStatus() ==
          PrivacyOptionsRequirementStatus.required;
    } catch (_) {}
    return shown;
  }

  Future<void> preload(String adUnitId) async {
    if (!_ready) return;
    if (_ads.containsKey(adUnitId) || !_loading.add(adUnitId)) return;
    final completed = Completer<void>();
    try {
      RewardedAd.load(
        adUnitId: adUnitId,
        request: const AdRequest(),
        rewardedAdLoadCallback: RewardedAdLoadCallback(
          onAdLoaded: (ad) {
            _ads[adUnitId]?.dispose();
            _ads[adUnitId] = ad;
            _loading.remove(adUnitId);
            if (!completed.isCompleted) completed.complete();
          },
          onAdFailedToLoad: (_) {
            _loading.remove(adUnitId);
            if (!completed.isCompleted) completed.complete();
          },
        ),
      );
    } catch (_) {
      _loading.remove(adUnitId);
      if (!completed.isCompleted) completed.complete();
    }
    return completed.future;
  }

  Future<bool> showRewarded(String adUnitId) async {
    if (!_ready) return false;
    final ad = _ads.remove(adUnitId);
    if (ad == null) {
      await preload(adUnitId);
      return false;
    }
    final result = Completer<bool>();
    var earned = false;
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        preload(adUnitId);
        if (!result.isCompleted) result.complete(earned);
      },
      onAdFailedToShowFullScreenContent: (ad, _) {
        ad.dispose();
        preload(adUnitId);
        if (!result.isCompleted) result.complete(false);
      },
    );
    ad.show(onUserEarnedReward: (_, reward) => earned = reward.amount > 0);
    return result.future;
  }

  void dispose() {
    for (final ad in _ads.values) {
      ad.dispose();
    }
    _ads.clear();
  }
}
