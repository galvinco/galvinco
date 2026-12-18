import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class AdConsentService {
  AdConsentService._();

  static final ValueNotifier<bool> isPrivacyOptionsRequired =
      ValueNotifier<bool>(false);

  static bool _adsInitialized = false;
  static Future<void>? _inflightInit;

  static bool get _isSupportedPlatform =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  static Future<void> initializeConsentAndAds() async {
    if (!_isSupportedPlatform) {
      isPrivacyOptionsRequired.value = false;
      return;
    }

    final existing = _inflightInit;
    if (existing != null) {
      return existing;
    }

    final future = _runConsentAndAdsInit();
    _inflightInit = future;
    try {
      await future;
    } finally {
      if (identical(_inflightInit, future)) {
        _inflightInit = null;
      }
    }
  }

  static Future<void> _runConsentAndAdsInit() async {
    final completer = Completer<void>();
    final params = ConsentRequestParameters();
    var finalized = false;

    Future<void> finalizeOnce() async {
      if (finalized) return;
      finalized = true;
      await _refreshPrivacyOptionsStatus();
      await _initializeMobileAdsIfAllowed();
      if (!completer.isCompleted) {
        completer.complete();
      }
    }

    try {
      ConsentInformation.instance.requestConsentInfoUpdate(
        params,
        () {
          unawaited(() async {
            try {
              final formCompleter = Completer<void>();
              ConsentForm.loadAndShowConsentFormIfRequired(
                (FormError? _) {
                  if (!formCompleter.isCompleted) {
                    formCompleter.complete();
                  }
                },
              );
              await formCompleter.future.timeout(
                const Duration(seconds: 8),
                onTimeout: () {},
              );
            } catch (_) {
              // Ignore form errors and finalize safely.
            } finally {
              await finalizeOnce();
            }
          }());
        },
        (FormError _) {
          unawaited(finalizeOnce());
        },
      );
    } catch (_) {
      await finalizeOnce();
    }

    try {
      await completer.future.timeout(
        const Duration(seconds: 8),
        onTimeout: () async {
          await finalizeOnce();
        },
      );
    } catch (_) {
      await finalizeOnce();
    }
  }

  static Future<void> _refreshPrivacyOptionsStatus() async {
    if (!_isSupportedPlatform) return;
    try {
      final status = await ConsentInformation.instance
          .getPrivacyOptionsRequirementStatus()
          .timeout(const Duration(seconds: 4));
      isPrivacyOptionsRequired.value =
          status == PrivacyOptionsRequirementStatus.required;
    } catch (_) {
      isPrivacyOptionsRequired.value = false;
    }
  }

  static Future<void> _initializeMobileAdsIfAllowed() async {
    if (!_isSupportedPlatform || _adsInitialized) return;
    try {
      final canRequestAds = await ConsentInformation.instance
          .canRequestAds()
          .timeout(const Duration(seconds: 4));
      if (!canRequestAds) return;

      await MobileAds.instance.initialize().timeout(const Duration(seconds: 8));
      _adsInitialized = true;
    } catch (_) {
      // Leave _adsInitialized false so a later retry can recover if needed.
    }
  }

  static Future<String?> showPrivacyOptionsForm() async {
    if (!_isSupportedPlatform) {
      return 'Privacy options are not supported on this platform.';
    }

    final completer = Completer<String?>();

    void completeOnce(String? value) {
      if (!completer.isCompleted) {
        completer.complete(value);
      }
    }

    try {
      ConsentForm.showPrivacyOptionsForm(
        (FormError? formError) {
          unawaited(() async {
            await _refreshPrivacyOptionsStatus();
            await _initializeMobileAdsIfAllowed();
            completeOnce(formError?.message);
          }());
        },
      );
    } catch (e) {
      completeOnce(e.toString());
    }

    return completer.future.timeout(
      const Duration(seconds: 10),
      onTimeout: () {
        completeOnce('Consent form timed out.');
        return 'Consent form timed out.';
      },
    );
  }
}
