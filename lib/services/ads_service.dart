import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'premium_service.dart';

/// Interstitial ads after quiz completion, capped so they stay occasional.
/// The quiz result is always shown first. The ad is only offered when the
/// user taps Back to home, and any failure simply returns to home.
class AdsService {
  AdsService._();
  static final AdsService instance = AdsService._();

  static const String interstitialAdUnitId =
      'ca-app-pub-5087390772266502/1957610032';
  static const String _kQuizCompletions = 'parluma_quiz_completions_for_ads';

  /// Show at most once every 3 completed quizzes.
  static const int showEveryCompletions = 3;

  InterstitialAd? _interstitialAd;
  bool _loading = false;

  bool get _adsSupported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  void preloadInterstitial() {
    if (!_adsSupported ||
        PremiumService.instance.isPremium ||
        _interstitialAd != null ||
        _loading) {
      return;
    }
    _loading = true;
    try {
      InterstitialAd.load(
        adUnitId: interstitialAdUnitId,
        request: const AdRequest(),
        adLoadCallback: InterstitialAdLoadCallback(
          onAdLoaded: (ad) {
            _loading = false;
            _interstitialAd = ad;
          },
          onAdFailedToLoad: (_) {
            _loading = false;
            _interstitialAd = null;
          },
        ),
      );
    } catch (_) {
      _loading = false;
      _interstitialAd = null;
    }
  }

  /// Call after the quiz result screen is already visible and the user
  /// chooses to leave it. Returns after the ad closes, or immediately
  /// when no ad should be shown or no ad is ready.
  Future<void> maybeShowInterstitialAfterQuiz() async {
    if (!_adsSupported || PremiumService.instance.isPremium) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      final count = (prefs.getInt(_kQuizCompletions) ?? 0) + 1;
      await prefs.setInt(_kQuizCompletions, count);
      if (count % showEveryCompletions != 0) {
        preloadInterstitial();
        return;
      }
      final ad = _interstitialAd;
      if (ad == null) {
        preloadInterstitial();
        return;
      }
      _interstitialAd = null;
      final closed = Completer<void>();
      ad.fullScreenContentCallback = FullScreenContentCallback(
        onAdDismissedFullScreenContent: (ad) {
          ad.dispose();
          if (!closed.isCompleted) closed.complete();
        },
        onAdFailedToShowFullScreenContent: (ad, error) {
          ad.dispose();
          if (!closed.isCompleted) closed.complete();
        },
      );
      await ad.show();
      await closed.future.timeout(
        const Duration(seconds: 60),
        onTimeout: () {},
      );
      preloadInterstitial();
    } catch (_) {
      // Never block navigation because of an ad.
      return;
    }
  }
}
