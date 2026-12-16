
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

    ConsentInformation.instance.requestConsentInfoUpdate(
      params,
      () async {
        try {
          await ConsentForm.loadAndShowConsentFormIfRequired(
            (FormError? formError) async {
              await _refreshPrivacyOptionsStatus();
              await _initializeMobileAdsIfAllowed();
              if (!completer.isCompleted) {
                completer.complete();
              }
            },
          );
        } catch (_) {
          await _refreshPrivacyOptionsStatus();
          await _initializeMobileAdsIfAllowed();
          if (!completer.isCompleted) {
            completer.complete();
          }
        }
      },
      (FormError error) async {
        await _refreshPrivacyOptionsStatus();
        await _initializeMobileAdsIfAllowed();
        if (!completer.isCompleted) {
          completer.complete();
        }
      },
    );

    await completer.future;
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
    try {
      final canRequestAds = await ConsentInformation.instance.canRequestAds();
      if (canRequestAds) {
        _adsInitialized = true;
        await MobileAds.instance.initialize();
      }
    } catch (_) {
      if (!_adsInitialized) {
        _adsInitialized = true;
        await MobileAds.instance.initialize();
      }
    }
  }

  static Future<String?> showPrivacyOptionsForm() async {
    final completer = Completer<String?>();

    ConsentForm.showPrivacyOptionsForm(
      (FormError? formError) async {
        await _refreshPrivacyOptionsStatus();
        await _initializeMobileAdsIfAllowed();
        if (!completer.isCompleted) {
          completer.complete(formError?.message);
        }
      },
    );

    return completer.future;
  }
}



