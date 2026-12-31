import 'dart:async';
import 'package:flutter/foundation.dart';

class AdConsentService {
  AdConsentService._();

  static final ValueNotifier<bool> isPrivacyOptionsRequired =
      ValueNotifier<bool>(false);

  static Future<void> initializeConsentAndAds() async {
    isPrivacyOptionsRequired.value = false;
  }

  static Future<String?> showPrivacyOptionsForm() async {
    if (kIsWeb) {
      return 'Privacy options are not supported on this platform.';
    }
    return null;
  }
}
