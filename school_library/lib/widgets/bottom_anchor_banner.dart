import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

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

  static const String _androidTestBannerId =
      'ca-app-pub-3940256099942544/6300978111';

  static const String _homeBannerId =
      'ca-app-pub-9733054422329844/3729929119';
  static const String _examVaultBannerId =
      'ca-app-pub-9733054422329844/7286030748';
  static const String _profileBannerId =
      'ca-app-pub-9733054422329844/9123379108';

  String get _adUnitId {
    if (kDebugMode) {
      return _androidTestBannerId;
    }
    if (!Platform.isAndroid) {
      return _androidTestBannerId;
    }
    switch (placement) {
      case AnchorBannerPlacement.home:
        return _homeBannerId;
      case AnchorBannerPlacement.examVault:
        return _examVaultBannerId;
      case AnchorBannerPlacement.profile:
        return _profileBannerId;
    }
  }

  @override
  State<BottomAnchorBanner> createState() => _BottomAnchorBannerState();
}

class _BottomAnchorBannerState extends State<BottomAnchorBanner> {
  BannerAd? _bannerAd;
  bool _isLoaded = false;

  @override
  void initState() {
    super.initState();
    _loadAd();
  }

  Future<void> _loadAd() async {
    try {
      final canRequestAds = await ConsentInformation.instance.canRequestAds();
      if (!canRequestAds || !mounted) return;

      final ad = BannerAd(
        adUnitId: widget._adUnitId,
        size: AdSize.banner,
        request: const AdRequest(),
        listener: BannerAdListener(
          onAdLoaded: (ad) {
            if (!mounted) {
              ad.dispose();
              return;
            }
            setState(() {
              _bannerAd = ad as BannerAd;
              _isLoaded = true;
            });
          },
          onAdFailedToLoad: (ad, error) {
            ad.dispose();
            if (mounted) {
              setState(() {
                _bannerAd = null;
                _isLoaded = false;
              });
            }
          },
        ),
      );
      await ad.load();
    } catch (_) {
      if (mounted) {
        setState(() {
          _bannerAd = null;
          _isLoaded = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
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
        width: ad.size.width.toDouble(),
        height: ad.size.height.toDouble(),
        child: AdWidget(ad: ad),
      ),
    );
  }
}




