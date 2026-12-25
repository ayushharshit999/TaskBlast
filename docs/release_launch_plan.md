# TaskBlast Release & AdMob Launch Plan

**App ID (Package):** `com.ayushharshit999.taskblast`  
**Target Version:** `1.1.0+2` (upgrading from Closed Testing `1.0.0+1`)  
**AdMob App ID:** `ca-app-pub-6537470414080928~9361549222`  
**Rewarded Ad Unit (`TaskBlast Rewarded`):** `ca-app-pub-6537470414080928/4616489003`  
**Native Ad Unit (`TaskBlast Native Shop`):** `ca-app-pub-6537470414080928/8308642802`

---

## Phase 1 — Release-Mode Verification with Google Test Ad IDs
**Goal:** Verify R8/ProGuard, native ad rendering, and rewarded ad callbacks on a physical device in `--release` mode without triggering AdMob invalid-traffic flags or hitting new-unit `ERROR_CODE_NO_FILL`.

- Run `flutter run --release` on the connected Android device (`SM S721B`) **without** production `--dart-define` / `-P` overrides (falls back to Google's official test AdMob IDs).
- **Test Checklist on Device:**
  1. **Quest Shop Native Ad:** Open Quest Shop and verify the `listTile` Native Ad card renders cleanly above/within the shop items.
  2. **Watch Ad for Coins (+25):** Trigger the rewarded ad in Quest Shop (`0/10` daily limit), complete the test ad, and verify `+25` coins are awarded.
  3. **2x Daily Reward:** Clear app data (or use a fresh day) to open the 7-day Daily Reward modal, verify the `2x` rewarded ad option appears, watch the test ad, and verify doubled coins are credited.
  4. **Core Regression Check:** Verify task creation, task completion animation/sound, streak/freeze logic, and reminders work cleanly in release mode.

---

## Phase 2 — Lock Version & Sync Git Branches (`Develop` → Release/Master)
**Goal:** Ensure the exact release version (`1.1.0+2`) and updated privacy policy (`docs/privacy-policy.html`) are committed and pushed cleanly.

- Confirm `pubspec.yaml` is set to `version: 1.1.0+2`.
- Run `flutter analyze` and `flutter test` to verify 0 issues and all tests passing.
- Commit `pubspec.yaml` and `docs/release_launch_plan.md` on `Develop` (leaving unrelated local files untouched).
- Merge `Develop` into the target release branch (`Release` / `master`) and push to remote.
- Verify `https://ayushharshit999.github.io/TaskBlast/privacy-policy.html` is serving the updated AdMob & UMP privacy policy.

---

## Phase 3 — Build the Production `.aab` (With Real AdMob IDs)
**Goal:** Produce the Play Store-ready Android App Bundle signed with `android/key.properties` and injected with production AdMob IDs.

- Run from the release branch:
  ```bash
  flutter build appbundle --release \
    --dart-define=ADMOB_REWARDED_ID_ANDROID=ca-app-pub-6537470414080928/4616489003 \
    --dart-define=ADMOB_NATIVE_ID_ANDROID=ca-app-pub-6537470414080928/8308642802 \
    -PADMOB_APP_ID=ca-app-pub-6537470414080928~9361549222
  ```
- Output artifact: `build/app/outputs/bundle/release/app-release.aab`.

---

## Phase 4 — Play Console Upload & AdMob Store Linking
**Goal:** Submit the `.aab` + updated Play Console declarations together, then link the store listing in AdMob once live.

- **Google Play Console (Already Updated in Draft):**
  - `Ads`: **Yes, my app contains ads** (saved).
  - `Advertising ID`: **Yes** (`Advertising or marketing`, `Analytics`, `Fraud prevention, security, and compliance`) (saved).
  - `Data safety`: Updated for `Approximate location`, `Crash logs`, `Diagnostics`, `App interactions`, and `Device or other IDs` (saved).
- **Release Upload:**
  1. Upload `app-release.aab` (`1.1.0+2`) to **Closed testing** (or **Production** when ready).
  2. Open **Publishing overview** and send all pending changes (new `.aab` + App content declarations) for Google Play review together.
- **Post-Production AdMob Step:**
  - Once TaskBlast is approved and live in **Production** on Google Play, open **AdMob → TaskBlast → App settings → App store details → Add** and link `com.ayushharshit999.taskblast` so AdMob completes app review and begins serving live ads.
