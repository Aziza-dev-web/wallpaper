import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import '../constants/ad_unit_ids.dart';
import '../constants/app_constants.dart';

final adMobServiceProvider = Provider<AdMobService>((ref) {
  final service = AdMobService()..preloadInterstitial();
  ref.onDispose(service.dispose);
  return service;
});

class AdMobService {
  InterstitialAd? _interstitialAd;
  int _wallpaperViewCount = 0;
  bool _isLoading = false;

  void preloadInterstitial() {
    if (_isLoading || _interstitialAd != null) return;
    _isLoading = true;

    InterstitialAd.load(
      adUnitId: AdUnitIds.interstitialAdUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _isLoading = false;
          _interstitialAd = ad;
          ad.fullScreenContentCallback = FullScreenContentCallback(
            onAdDismissedFullScreenContent: (ad) {
              ad.dispose();
              _interstitialAd = null;
              preloadInterstitial();
            },
            onAdFailedToShowFullScreenContent: (ad, _) {
              ad.dispose();
              _interstitialAd = null;
              preloadInterstitial();
            },
          );
        },
        onAdFailedToLoad: (_) {
          _isLoading = false;
          _interstitialAd = null;
        },
      ),
    );
  }

  void trackWallpaperView({required bool isPro}) {
    if (isPro) {
      _interstitialAd?.dispose();
      _interstitialAd = null;
      return;
    }

    _wallpaperViewCount++;
    if (_wallpaperViewCount % AppConstants.interstitialEveryNViews == 0) {
      if (_interstitialAd != null) {
        _interstitialAd!.show();
        _interstitialAd = null;
      } else {
        preloadInterstitial();
      }
    }
  }

  void dispose() {
    _interstitialAd?.dispose();
  }
}
