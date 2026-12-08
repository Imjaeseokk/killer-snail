import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:google_mobile_ads/src/ad_instance_manager.dart';
import 'package:google_mobile_ads/src/ump/user_messaging_channel.dart';
import 'package:immortal_snail/services/ad_service.dart';

class TestConsent extends ConsentInformation {
  bool allowed = true;

  @override
  void requestConsentInfoUpdate(
    ConsentRequestParameters params,
    OnConsentInfoUpdateSuccessListener successListener,
    OnConsentInfoUpdateFailureListener failureListener,
  ) => successListener();
  @override
  Future<bool> canRequestAds() async => allowed;
  @override
  Future<PrivacyOptionsRequirementStatus>
  getPrivacyOptionsRequirementStatus() async =>
      PrivacyOptionsRequirementStatus.required;
  @override
  Future<bool> isConsentFormAvailable() async => true;
  @override
  Future<ConsentStatus> getConsentStatus() async => ConsentStatus.obtained;
  @override
  Future<void> reset() async {}
}

class TestMessaging extends UserMessagingChannel {
  TestMessaging(this.consent) : super(const MethodChannel('test-ump'));
  final TestConsent consent;
  @override
  Future<FormError?> loadAndShowConsentFormIfRequired() async => null;
  @override
  Future<FormError?> showPrivacyOptionsForm() async {
    consent.allowed = false;
    return null;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late ConsentInformation originalConsent;
  late UserMessagingChannel originalMessaging;
  late TestConsent consent;
  var sdkInitializations = 0;

  setUp(() {
    originalConsent = ConsentInformation.instance;
    originalMessaging = UserMessagingChannel.instance;
    consent = TestConsent();
    ConsentInformation.instance = consent;
    UserMessagingChannel.instance = TestMessaging(consent);
    sdkInitializations = 0;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(instanceManager.channel, (call) async {
          if (call.method == 'MobileAds#initialize') {
            sdkInitializations++;
            return InitializationStatus(<String, AdapterStatus>{});
          }
          return null;
        });
  });
  tearDown(() {
    ConsentInformation.instance = originalConsent;
    UserMessagingChannel.instance = originalMessaging;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(instanceManager.channel, null);
  });

  test(
    'consent that does not permit ad requests prevents SDK startup',
    () async {
      consent.allowed = false;
      final ads = AdService();
      expect(await ads.initialize(), isFalse);
      expect(ads.ready, isFalse);
      expect(sdkInitializations, 0);
      ads.dispose();
    },
  );

  test(
    'changed privacy choices stop further ad use when requests are denied',
    () async {
      final ads = AdService();
      expect(await ads.initialize(), isTrue);
      expect(ads.ready, isTrue);
      expect(ads.privacyOptionsRequired, isTrue);
      expect(sdkInitializations, 1);
      expect(await ads.showPrivacyOptions(), isTrue);
      expect(ads.ready, isFalse);
      expect(await ads.showRewarded('unused-test-unit'), isFalse);
      expect(sdkInitializations, 1);
      ads.dispose();
    },
  );
}
