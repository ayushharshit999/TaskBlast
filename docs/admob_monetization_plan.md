# TaskBlast AdMob Monetization — Design & Phase-by-Phase Plan

## 1. Strategy & Guardrails

- **No Bottom Banner Ads**: Keep the Home screen, floating bottom navigation bar, and center `+` FAB completely uncluttered and free from accidental tap risk.
- **No Forced Interstitials**: Never interrupt task completion or app launch with forced full-screen ads.
- **Rewarded-First Economy**: Opt-in Rewarded Video Ads (highest eCPM) paired with 1 clearly labeled Native Ad in **Quest Shop 🛒**.
- **Test IDs First**: Use Google's official AdMob Test App ID & Test Ad Unit IDs in debug/development builds, swapping to production IDs only for release builds.

---

## 2. Phase-by-Phase Implementation Plan

### Phase 1: AdMob SDK, Consent (UMP) & Service Foundation
**Goal**: Safely integrate `google_mobile_ads` without breaking widget tests or non-mobile targets.

1. **Dependencies (`pubspec.yaml`)**:
   - Add `google_mobile_ads`.
2. **Android Configuration (`android/app/src/main/AndroidManifest.xml`)**:
   - Add `<meta-data android:name="com.google.android.gms.ads.APPLICATION_ID" android:value="..."/>` (starting with Google's official test App ID `ca-app-pub-3940256099942544~3347511713` until production IDs are provided).
3. **Ad Service (`lib/services/ad_service.dart`)**:
   - Initialize `MobileAds.instance.initialize()` and Google UMP (`ConsentInformation`) on mobile platforms (no-op on desktop/tests).
   - Provide clean methods: `loadRewardedAd()`, `showRewardedAd(...)`, and `isRewardedReady`.
4. **Tests**:
   - Verify `AdService` safely no-ops in widget tests without `MissingPluginException` crashes.

---

### Phase 2: Rewarded Ads in Quest Shop + 10/Day Cap
**Goal**: Let users watch a rewarded ad to earn **+15 🪙**, capped at **10 ads per calendar day**.

1. **Store Logic (`lib/data/task_store.dart`)**:
   - Add persisted fields:
     - `String? lastAdRewardDate;` (`dayKey` of today)
     - `int dailyAdRewardsUsed = 0;`
   - Add `static const maxDailyAdRewards = 10;` and `static const adRewardCoins = 15;`
   - Add getters/methods:
     - `int get remainingDailyAdRewards` (returns `10` if `lastAdRewardDate != todayKey`, else `(10 - dailyAdRewardsUsed).clamp(0, 10)`).
     - `bool get canWatchRewardedAd => remainingDailyAdRewards > 0;`
     - `int claimAdReward()` (resets counter if new day, increments `dailyAdRewardsUsed`, adds `15` to `coins`, persists).
2. **UI (`lib/screens/shop_screen.dart`)**:
   - Add a **Free Coins 🎬** card under **POWER-UPS ⚡**:
     - Shows `Watch Ad for +15 🪙` and remaining count (`X/10 left today`).
     - Disabled cleanly when `0/10 left today`.
   - **Low-Balance Prompt**: When tapping a shop item with `coins < item.price` and `canWatchRewardedAd`, offer an inline action `"Watch Ad (+15 🪙)"` in the snackbar or dialog.
3. **Tests (`test/widget_test.dart`)**:
   - Verify `claimAdReward()` awards `+15` coins up to 10 times/day, blocks the 11th claim, and resets the counter on a new calendar day.

---

### Phase 3: Double Daily Login Reward (`2× 🪙` via Rewarded Ad)
**Goal**: High-engagement opt-in boost inside the 7-day Daily Login Reward box.

1. **Store Logic (`lib/data/task_store.dart`)**:
   - Update `claimDailyReward({bool doubled = false})` so Days 1–6 award `rewardCoins * 2` when `doubled == true` (while Day 7 remains `1 🧊 Streak Freeze`).
2. **UI (`lib/widgets/daily_reward_dialog.dart`)**:
   - On Days 1–6, show a secondary CTA alongside `"Claim +X 🪙!"`:
     - `"Claim 2× (+${rewardCoins * 2} 🪙) 🎬"` (only shown when a rewarded ad is ready and `canWatchRewardedAd` is true).
3. **Tests**:
   - Verify `claimDailyReward(doubled: true)` doubles Days 1–6 coins and leaves Day 7 at `1 🧊`.

---

### Phase 4: Native Ad in Quest Shop
**Goal**: Add 1 non-intrusive, clearly labeled Native Ad inside `ShopScreen`.

1. **Android Native Layout (`android/app/src/main/res/layout/quest_shop_native_ad.xml` + `NativeAdFactory`)**:
   - Register a `GoogleMobileAdsPlugin.NativeAdFactory` in `MainActivity.kt` matching TaskBlast's rounded card look, with a clear `Ad` badge (`#FEF3C7` pill) as required by AdMob policy.
2. **Flutter Integration (`lib/screens/shop_screen.dart`)**:
   - Load 1 `NativeAd` when `ShopScreen` opens (disposed in `dispose()`), and render it cleanly between **Power-Ups** and **Avatar Frames** (only if `adLoaded && !store.adsRemoved`).
3. **Tests**:
   - Verify `ShopScreen` builds and disposes cleanly when `NativeAd` is unavailable in test environments.

---

### Phase 5: Compliance & Optional "Remove Ads" IAP
**Goal**: Play Store readiness and premium upgrade path.

1. **Privacy Policy (`docs/privacy-policy.html`)**:
   - Update privacy policy with Google AdMob SDK & personalized/non-personalized ad disclosures.
2. **Play Console Checklist**:
   - Swap Test AdMob App ID & Ad Unit IDs to production IDs.
   - Declare **"Contains ads"** in Google Play Console App Content.
3. **Optional "Remove Ads" IAP**:
   - Add `bool adsRemoved = false;` to `TaskStore` and hide the Shop Native Ad when purchased (while keeping optional Rewarded Ads available).

---

## 3. Production Release & Play Console Checklist

### Building with Production AdMob IDs
Debug and test builds default to Google's official Test IDs. For a Play Store release, pass your real AdMob IDs at build time:

```bash
flutter build appbundle --release \
  --dart-define=ADMOB_REWARDED_ID_ANDROID=ca-app-pub-XXXXXXXXXXXXXXXX/YYYYYYYYYY \
  --dart-define=ADMOB_NATIVE_ID_ANDROID=ca-app-pub-XXXXXXXXXXXXXXXX/ZZZZZZZZZZ \
  -PADMOB_APP_ID=ca-app-pub-XXXXXXXXXXXXXXXX~WWWWWWWWWW
```

### Google Play Console Steps
1. **App Content → Ads**: Select **"Yes, my app contains ads"**.
2. **App Content → Privacy Policy**: Host/link the updated `docs/privacy-policy.html`.
3. **App Content → Data Safety**: Declare Google AdMob's collected data types (`Device or other IDs` / Advertising ID, `App interactions`, `Diagnostics` for advertising & analytics).
4. **AdMob Console**: Link your Play Store listing once published and verify `app-ads.txt` if using a developer website.
