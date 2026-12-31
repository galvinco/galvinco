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
      final ad = await _startAppSdk.loadBannerAd(
        StartAppBannerType.BANNER,
        prefs: StartAppAdPreferences(adTag: widget._placementTag),
        onAdImpression: () {},
        onAdClicked: () {},
      );
      if (!mounted) return;
      setState(() {
        _bannerAd = ad;
        _isLoaded = true;
      });
    } on StartAppException {
      if (!mounted) return;
      setState(() {
        _bannerAd = null;
        _isLoaded = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _bannerAd = null;
        _isLoaded = false;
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
