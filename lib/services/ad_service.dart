import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

/// Wraps Google Mobile Ads initialization, UMP consent, and rewarded ad loading.
/// Safely no-ops on unsupported platforms and in widget tests.
abstract final class AdService {
  static bool _initialized = false;
  static bool _loadingRewarded = false;
  static RewardedAd? _rewardedAd;

  static bool get isSupportedPlatform => _isMobile;

  static bool get _isMobile =>
      !kIsWeb && (Platform.isAndroid || Platform.isIOS);

  static String get rewardedAdUnitId =>
      !kIsWeb && Platform.isAndroid
      ? const String.fromEnvironment(
          'ADMOB_REWARDED_ID_ANDROID',
          defaultValue: 'ca-app-pub-3940256099942544/5224354917',
        )
      : const String.fromEnvironment(
          'ADMOB_REWARDED_ID_IOS',
          defaultValue: 'ca-app-pub-3940256099942544/1712485313',
        );

  static String get nativeAdUnitId =>
      !kIsWeb && Platform.isAndroid
      ? const String.fromEnvironment(
          'ADMOB_NATIVE_ID_ANDROID',
          defaultValue: 'ca-app-pub-3940256099942544/2247696110',
        )
      : const String.fromEnvironment(
          'ADMOB_NATIVE_ID_IOS',
          defaultValue: 'ca-app-pub-3940256099942544/3986624511',
        );

  static bool get isRewardedReady => _rewardedAd != null;

  static Future<void> initialize() async {
    if (_initialized || !_isMobile) return;
    _initialized = true;

    try {
      await _gatherConsent();
      await MobileAds.instance.initialize();
      loadRewardedAd();
    } catch (_) {
      // Ignore initialization errors in restricted/offline/test environments.
    }
  }

  static Future<void> _gatherConsent() {
    final completer = Completer<void>();
    try {
      ConsentInformation.instance.requestConsentInfoUpdate(
        ConsentRequestParameters(),
        () {
          ConsentForm.loadAndShowConsentFormIfRequired((_) {
            if (!completer.isCompleted) completer.complete();
          });
        },
        (_) {
          if (!completer.isCompleted) completer.complete();
        },
      );
    } catch (_) {
      if (!completer.isCompleted) completer.complete();
    }
    return completer.future;
  }

  static void loadRewardedAd() {
    if (!_isMobile || _loadingRewarded || _rewardedAd != null) return;
    _loadingRewarded = true;
    try {
      RewardedAd.load(
        adUnitId: rewardedAdUnitId,
        request: const AdRequest(),
        rewardedAdLoadCallback: RewardedAdLoadCallback(
          onAdLoaded: (ad) {
            _loadingRewarded = false;
            _rewardedAd = ad;
          },
          onAdFailedToLoad: (_) {
            _loadingRewarded = false;
            _rewardedAd = null;
          },
        ),
      );
    } catch (_) {
      _loadingRewarded = false;
      _rewardedAd = null;
    }
  }

  static Future<bool> showRewardedAd() async {
    final ad = _rewardedAd;
    if (ad == null) {
      loadRewardedAd();
      return false;
    }
    _rewardedAd = null;

    final completer = Completer<bool>();
    var earned = false;

    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        loadRewardedAd();
        if (!completer.isCompleted) completer.complete(earned);
      },
      onAdFailedToShowFullScreenContent: (ad, _) {
        ad.dispose();
        loadRewardedAd();
        if (!completer.isCompleted) completer.complete(false);
      },
    );

    await ad.show(
      onUserEarnedReward: (_, _) {
        earned = true;
      },
    );
    return completer.future;
  }
}
