import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:startapp_sdk/startapp.dart';

enum AnchorBannerPlacement {
  home,
  examVault,
  profile,
}

class BottomAnchorBanner extends StatefulWidget {
  final AnchorBannerPlacement placement;
  final Color backgroundColor;

  const BottomAnchorBanner({
    super.key,
    required this.placement,
    this.backgroundColor = const Color(0xFF121622),
  });

  String get _placementTag {
    switch (placement) {
      case AnchorBannerPlacement.home:
        return 'home_screen';
      case AnchorBannerPlacement.examVault:
        return 'exam_vault';
      case AnchorBannerPlacement.profile:
        return 'profile';
    }
  }

  @override
  State<BottomAnchorBanner> createState() => _BottomAnchorBannerState();
}

class _BottomAnchorBannerState extends State<BottomAnchorBanner> {
  final StartAppSdk _startAppSdk = StartAppSdk();
  StartAppBannerAd? _bannerAd;
  bool _isLoaded = false;
  String? _lastError;

  static bool get _isSupportedPlatform =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  @override
  void initState() {
    super.initState();
    unawaited(_loadAd());
  }

  Future<void> _loadAd() async {
    if (!_isSupportedPlatform) return;

    try {
      _startAppSdk.setTestAdsEnabled(true);
      final ad = await _startAppSdk.loadBannerAd(
        StartAppBannerType.BANNER,
        prefs: StartAppAdPreferences(adTag: widget._placementTag),
        onAdImpression: () {
          debugPrint('StartApp test impression: ${widget._placementTag}');
        },
        onAdClicked: () {
          debugPrint('StartApp test click: ${widget._placementTag}');
        },
      );
      if (!mounted) return;
      setState(() {
        _bannerAd = ad;
        _isLoaded = true;
        _lastError = null;
      });
    } on StartAppException catch (e) {
      debugPrint('StartAppException (${widget._placementTag}): ${e.message}');
      if (!mounted) return;
      setState(() {
        _bannerAd = null;
        _isLoaded = false;
        _lastError = e.message;
      });
    } catch (e) {
      debugPrint('StartApp banner error (${widget._placementTag}): $e');
      if (!mounted) return;
      setState(() {
        _bannerAd = null;
        _isLoaded = false;
        _lastError = '$e';
      });
    }
  }

  @override
  void dispose() {
    _bannerAd = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ad = _bannerAd;
    if (!_isLoaded || ad == null) {
      if (kDebugMode && _lastError != null) {
        return Container(
          width: double.infinity,
          color: widget.backgroundColor,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          alignment: Alignment.center,
          child: Text(
            'StartApp test error (${widget._placementTag}): $_lastError',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Color(0xFFD4AF37), fontSize: 11),
          ),
        );
      }
      return const SizedBox.shrink();
    }

    return Container(
      width: double.infinity,
      color: widget.backgroundColor,
      padding: const EdgeInsets.symmetric(vertical: 4),
      alignment: Alignment.center,
      child: SizedBox(
        height: 56,
        child: StartAppBanner(ad),
      ),
    );
  }
}
