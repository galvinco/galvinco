import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class AdConsentService {
  AdConsentService._();

  static final ValueNotifier<bool> isPrivacyOptionsRequired =
      ValueNotifier<bool>(false);

  static bool _adsInitialized = false;

  static Future<void> initializeConsentAndAds() async {
    final completer = Completer<void>();
    final params = ConsentRequestParameters();

    void finishOnce() {
      if (!completer.isCompleted) {
        completer.complete();
      }
    }

    try {
      ConsentInformation.instance.requestConsentInfoUpdate(
        params,
        () async {
          try {
            await ConsentForm.loadAndShowConsentFormIfRequired(
              (FormError? formError) async {
                await _refreshPrivacyOptionsStatus();
                await _initializeMobileAdsIfAllowed();
                finishOnce();
              },
            );
          } catch (_) {
            await _refreshPrivacyOptionsStatus();
            await _initializeMobileAdsIfAllowed();
            finishOnce();
          }
        },
        (FormError error) async {
          await _refreshPrivacyOptionsStatus();
          await _initializeMobileAdsIfAllowed();
          finishOnce();
        },
      );
    } catch (_) {
      await _refreshPrivacyOptionsStatus();
      await _initializeMobileAdsIfAllowed();
      finishOnce();
    }

    try {
      await completer.future.timeout(
        const Duration(seconds: 8),
        onTimeout: () async {
          await _refreshPrivacyOptionsStatus();
          await _initializeMobileAdsIfAllowed();
          finishOnce();
        },
      );
    } catch (_) {
      finishOnce();
    }
  }

  static Future<void> _refreshPrivacyOptionsStatus() async {
    try {
      final status =
          await ConsentInformation.instance.getPrivacyOptionsRequirementStatus();
      isPrivacyOptionsRequired.value =
          status == PrivacyOptionsRequirementStatus.required;
    } catch (_) {
      isPrivacyOptionsRequired.value = false;
    }
  }

  static Future<void> _initializeMobileAdsIfAllowed() async {
    if (_adsInitialized) return;
    _adsInitialized = true;
    try {
      final canRequestAds = await ConsentInformation.instance.canRequestAds();
      if (canRequestAds) {
        await MobileAds.instance.initialize();
      }
    } catch (_) {
      try {
        await MobileAds.instance.initialize();
      } catch (_) {}
    }
  }

  static Future<String?> showPrivacyOptionsForm() async {
    final completer = Completer<String?>();

    try {
      ConsentForm.showPrivacyOptionsForm(
        (FormError? formError) async {
          await _refreshPrivacyOptionsStatus();
          await _initializeMobileAdsIfAllowed();
          if (!completer.isCompleted) {
            completer.complete(formError?.message);
          }
        },
      );
    } catch (e) {
      if (!completer.isCompleted) {
        completer.complete(e.toString());
      }
    }

    return completer.future.timeout(
      const Duration(seconds: 10),
      onTimeout: () => 'Consent form timed out.',
    );
  }
}
