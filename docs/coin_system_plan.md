# TaskBlast Coin System — Design & Implementation Plan

## 1. Overview & Goals

TaskBlast already has a playful quest-style loop built around **XP**, **Levels**, **Streaks**, **Badges**, and **Celebrations**. Adding a **Coin Economy** bridges daily task completion with tangible in-app rewards and long-term motivation.

### Design Principles
- **Fair & Anti-Farm**: Toggling a task done/undone repeatedly or deleting/re-adding tasks must not generate infinite coins.
- **Backwards-Compatible**: Existing users on `taskblast.state.v3` in `SharedPreferences` must keep all tasks, XP, streaks, and categories with zero data loss.
- **Neo-Brutalist Fit**: All coin badges, shop cards, and purchase confirmations follow TaskBlast's existing design system (`AppColors`, `AppText`, `hardShadowCard`).

---

## 2. Coin Earning Mechanics (Sources)

| Trigger | Suggested Reward | Conditions & Notes |
| :--- | :--- | :--- |
| **Complete a Task** | **+5 base coins** | Granted when `toggleTask(id)` transitions a task from `done == false` to `done == true`. |
| **Priority Bonus** | **+5** (Normal/Medium) / **+10** (High) | Rewards tackling harder or more important missions (`Priority.medium`, `Priority.high`). |
| **On-Time / Early Bonus** | **+5 bonus coins** | Granted if `dateOnly(completedAt) <= dateOnly(task.due)`. |
| **100% Daily Completion** | **+25 bonus coins** | Granted once per calendar day when `todayProgress.total > 0 && todayProgress.done == todayProgress.total`. |
| **Streak Milestones** | **+15 / +50 / +100 coins** | Awarded once when reaching 3-day, 7-day, or 30-day streaks. |
| **Level-Up & Badges** | **+20** per level / **+30** per badge | Awarded when crossing a level threshold or unlocking a badge for the first time. |

---

## 3. Coin Spending Mechanics (Sinks / Quest Shop)

### A. Cosmetics & Personalization
1. **Premium Avatars & Avatar Frames**:
   - Expand `AvatarBadge` (`lib/screens/profile_screen.dart`) with purchasable premium avatars (e.g., `🐉`, `👾`, `🧙`, `👑`, `🤖`) and gradient/border frames (Gold, Neon, Galaxy, Rainbow) priced at **50–200 coins**.
2. **App Color Themes**:
   - Unlockable palettes alongside the default warm cream (`AppColors.canvas`): e.g., **Midnight Dark**, **Cyber Pink**, **Matcha Mint**, **Oceanic** (**150–300 coins**).
3. **Celebration Styles**:
   - Unlockable confetti/particle themes (Stars, Fire, Hearts, Coins) in `lib/widgets/completion_celebration.dart` (**100–200 coins**).

### B. Productivity Power-Ups
4. **Streak Freeze (`🧊 Streak Shield`)**:
   - Price: **75 coins** (stackable up to e.g. 2–3).
   - Effect: In `TaskStore._extendStreak(day)`, if `gap == 2` (missed exactly one day) and `streakFreezes > 0`, consume 1 freeze to preserve `streak` instead of resetting it to `1`.
5. **Double-XP Boost (24h)**:
   - Price: **75 coins**.
   - Effect: Doubles XP gained toward `level` for 24 hours from activation.

### C. Custom Real-Life Rewards ("Self-Reward Vault")
6. **User-Defined Rewards**:
   - Users can create personal real-life rewards with a custom title, emoji, and coin cost (e.g., *"30 mins gaming — 50 coins"*, *"Iced coffee — 100 coins"*).
   - Tapping **Redeem** deducts the coin cost and plays a celebratory confirmation.

---

## 4. Anti-Exploit Safeguards & Data Persistence

### Preventing Check/Uncheck Farming
- **Per-Task Reward Tracking**:
  - Store `int coinsEarned` (or `bool rewarded`) on `Task` (`lib/models/task_models.dart`), or reverse the exact `coinsEarned` amount when unchecking (`toggleTask` when `task.done == true`), clamped to `>= 0`.
  - Recommended: Store `int lastEarnedCoins` on `Task` (reset to `0` on uncheck after deducting `min(coins, lastEarnedCoins)`), AND cap/deduplicate daily 100% bonuses using a `String? lastDailyBonusDate` key so completing the last task twice in the same day only awards the daily bonus once.
- **Delete / Restore**:
  - Mirror `_bumpDay` behavior in `deleteTask` / `restoreTask` or keep earned coins tied to `lastDailyBonusDate` and task completion history.

### Persistence (`TaskStore`)
- Keep `_storageKey = 'taskblast.state.v3'` (or migrate cleanly) and default all new JSON fields safely in `_read(raw)`:
  - `int coins = json['coins'] as int? ?? 0;`
  - `int streakFreezes = json['streakFreezes'] as int? ?? 0;`
  - `String? lastDailyBonusDate = json['lastDailyBonusDate'] as String?;`
  - `List<String> unlockedShopItems = ... ?? [];`
  - `String activeFrameId = json['activeFrameId'] as String? ?? 'default';`
  - `String activeThemeId = json['activeThemeId'] as String? ?? 'default';`
  - `List<CustomReward> customRewards = ... ?? [];`

---

## 5. UI / UX Integration

- **Coin Pill**:
  - Display `🪙 <coins>` in the `HomeScreen` header (beside `AvatarBadge`) and in `ProfileScreen` (`_ProfileHero`).
  - Tapping the Coin Pill opens the **Quest Shop**.
- **Completion Celebration (`lib/widgets/completion_celebration.dart`)**:
  - Update the reward pill in `_CompletionCelebrationOverlay` to display both `+10 XP` and `+<N> 🪙` when a task is completed.
- **Quest Shop Screen / Sheet**:
  - Tabbed or sectioned layout: **Power-Ups**, **Cosmetics**, and **My Rewards** (custom real-life rewards).

---

## 6. Phase-by-Phase Implementation Plan

### Phase 1: Core Coin Loop & UI Feedback (MVP)
**Goal**: Users earn coins when completing tasks and see their balance everywhere.
1. **Data Model (`lib/models/task_models.dart`)**:
   - Add `int earnedCoins` (default `0`) to `Task` (`copyWith`, `toJson`, `fromJson`).
   - Add helper `int coinRewardForTask(Task task, DateTime completedAt)` (base + priority + on-time bonus).
2. **Store Logic (`lib/data/task_store.dart`)**:
   - Add `int coins = 0` and `String? lastDailyBonusDate`.
   - Update `toggleTask(id)`:
     - On complete: compute reward, add to `coins`, store `earnedCoins` on the task, check & award daily 100% bonus once per day (`lastDailyBonusDate != dayKey(today)`).
     - On uncheck: subtract `task.earnedCoins` from `coins` (clamped at `0`) and reset `earnedCoins: 0`.
   - Persist and load `coins` & `lastDailyBonusDate` in `_save()` / `_read()` / `_seed()` / `_initFresh()`.
3. **UI (`lib/screens/home_screen.dart`, `lib/screens/profile_screen.dart`, `lib/widgets/completion_celebration.dart`)**:
   - Add a `CoinPill` widget in `HomeScreen` header and `ProfileScreen` hero card.
   - Pass earned coins to `createCompletionCelebrationEntry` and show `+<N> 🪙` alongside `+10 XP`.
4. **Tests (`test/widget_test.dart`)**:
   - Verify completing a task awards coins (including priority & on-time bonuses).
   - Verify unchecking deducts the exact awarded coins and does not allow farming.
   - Verify daily 100% bonus is awarded only once per day.

### Phase 2: Quest Shop, Streak Freeze & Avatar/Frame Unlocks
**Goal**: Give users their first meaningful ways to spend coins.
1. **Shop Catalog (`lib/models/shop_models.dart`)**:
   - Define `ShopItem` (`id`, `title`, `description`, `emoji`, `price`, `category`: power-up / avatar / frame).
2. **Store Logic (`lib/data/task_store.dart`)**:
   - Add `int streakFreezes`, `List<String> unlockedItemIds`, `String activeFrameId`.
   - Add `bool purchaseItem(ShopItem item)` (validates balance, deducts coins, unlocks item or increments `streakFreezes`, persists).
   - Update `_extendStreak(DateTime day)` to consume 1 `streakFreezes` when `gap == 2`.
3. **UI (`lib/screens/shop_screen.dart`, `lib/screens/profile_screen.dart`)**:
   - Create `ShopScreen` (opened by tapping the `CoinPill` in `HomeScreen` or `ProfileScreen`).
   - Update `AvatarBadge` to render unlocked custom frames and allow equipping unlocked premium avatars.
4. **Tests**:
   - Verify purchasing fails cleanly when `coins < price`.
   - Verify purchasing deducts coins and unlocks item / increments `streakFreezes`.
   - Verify `Streak Freeze` preserves streak across a 1-day gap (`gap == 2`).

### Phase 3: Custom Real-Life Rewards ("Self-Reward Vault")
**Goal**: Let users define and redeem personal rewards for long-term motivation.
1. **Data Model (`lib/models/shop_models.dart`)**:
   - Add `CustomReward` (`id`, `title`, `emoji`, `cost`, `redeemedCount`).
2. **Store Logic (`lib/data/task_store.dart`)**:
   - Add `List<CustomReward> customRewards` with `addCustomReward`, `redeemCustomReward(id)`, `deleteCustomReward(id)`.
3. **UI (`lib/screens/shop_screen.dart`)**:
   - Add a **My Rewards** tab/section with an "Add Reward" bottom sheet and a celebratory redeem animation.
4. **Tests**:
   - Verify adding, redeeming (coin deduction + `redeemedCount++`), and deleting custom rewards.

### Phase 4: App Themes & Celebration Styles (Optional Polish)
**Goal**: Deep personalization for high-coin earners.
1. **Theming (`lib/theme/app_colors.dart`, `lib/main.dart`)**:
   - Refactor static `AppColors` usage or introduce an `AppThemePalette` inherited/resolved from `store.activeThemeId`.
2. **Celebrations (`lib/widgets/completion_celebration.dart`)**:
   - Support selectable particle styles/colors based on `store.activeCelebrationId`.
3. **Tests**:
   - Verify switching unlocked themes updates `activeThemeId` and persists across reload.
