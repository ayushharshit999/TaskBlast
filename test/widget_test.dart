import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:to_do_list/data/task_store.dart';
import 'package:to_do_list/main.dart';
import 'package:to_do_list/models/shop_models.dart';
import 'package:to_do_list/models/task_models.dart';
import 'package:to_do_list/screens/profile_screen.dart';
import 'package:to_do_list/services/ad_service.dart';
import 'package:to_do_list/services/discipline_notifications.dart';
import 'package:to_do_list/theme/app_colors.dart';
import 'package:to_do_list/widgets/coin_pill.dart';

void main() {
  testWidgets('home shows today progress and completing a task updates it', (
    tester,
  ) async {
    await tester.pumpWidget(TaskBlastApp(store: TaskStore.memory()));

    expect(find.text('TaskBlast 🚀'), findsOneWidget);
    expect(find.text('Hey Alex! 🎯'), findsOneWidget);
    expect(find.text('63%'), findsOneWidget);
    expect(find.text('5 of 8 missions done today · 63%'), findsOneWidget);
    expect(find.text('Finish math worksheet'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Mark done').first);
    await tester.pump();

    expect(find.text('75%'), findsOneWidget);
    expect(find.text('6 of 8 missions done today · 75%'), findsOneWidget);
  });

  testWidgets('category chip filters the list', (tester) async {
    await tester.pumpWidget(TaskBlastApp(store: TaskStore.memory()));

    await tester.tap(find.byKey(const Key('chip-study')));
    await tester.pump();

    expect(find.text('Finish math worksheet'), findsOneWidget);
    expect(find.text('Read chapter 4'), findsOneWidget);
    expect(find.text('Walk sparky 🐕'), findsNothing);
  });

  testWidgets('empty title keeps the add sheet open with an error', (
    tester,
  ) async {
    await tester.pumpWidget(TaskBlastApp(store: TaskStore.memory()));

    await tester.tap(find.byKey(const Key('fab')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('📝  New Mission'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Blast Off! Add Mission 🚀'));
    await tester.tap(find.text('Blast Off! Add Mission 🚀'));
    await tester.pump();

    expect(
      find.text('⚠️ Mission needs a name before blastoff!'),
      findsOneWidget,
    );
    expect(find.text('New Mission! 🚀'), findsOneWidget);
  });

  testWidgets('adding a task returns it to the home list', (tester) async {
    await tester.pumpWidget(TaskBlastApp(store: TaskStore.memory()));

    await tester.tap(find.byKey(const Key('fab')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('📝  New Mission'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('task-title')), 'Feed the fish');
    await tester.ensureVisible(find.text('Blast Off! Add Mission 🚀'));
    await tester.tap(find.text('Blast Off! Add Mission 🚀'));
    await tester.pumpAndSettle();

    expect(find.text('Feed the fish'), findsOneWidget);
    expect(find.text('5 of 9 missions done today · 56%'), findsOneWidget);
  });

  testWidgets('tapping a task opens options and allows editing', (tester) async {
    await tester.pumpWidget(TaskBlastApp(store: TaskStore.memory()));

    await tester.tap(find.text('Finish math worksheet'));
    await tester.pumpAndSettle();

    expect(find.text('Edit Mission ✏️'), findsOneWidget);
    expect(find.text('Delete Mission 🗑️'), findsOneWidget);

    await tester.tap(find.text('Edit Mission ✏️'));
    await tester.pumpAndSettle();

    expect(find.text('Edit Mission ✏️'), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('task-title')),
      'Finish science worksheet',
    );
    await tester.ensureVisible(find.text('Save Changes ✅'));
    await tester.tap(find.text('Save Changes ✅'));
    await tester.pumpAndSettle();

    expect(find.text('Finish science worksheet'), findsOneWidget);
    expect(find.text('Finish math worksheet'), findsNothing);
  });

  testWidgets('profile opens from the avatar and shows the streak', (
    tester,
  ) async {
    await tester.pumpWidget(TaskBlastApp(store: TaskStore.memory()));

    await tester.tap(find.byType(AvatarBadge));
    await tester.pumpAndSettle();

    expect(find.text('Alex the Great 🌟'), findsOneWidget);
    expect(find.text('Lvl 12 · Quest Journeyman'), findsOneWidget);
    expect(find.text('🔥 12 DAY STREAK!'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Task Master'), 200);
    expect(find.text('Task Master'), findsOneWidget);
  });

  testWidgets('empty list shows the prompt to add a mission', (tester) async {
    final store = TaskStore.memory();
    for (final task in List.of(store.tasks)) {
      store.deleteTask(task.id);
    }

    await tester.pumpWidget(TaskBlastApp(store: store));

    expect(find.text('All clear, Captain! 🌟'), findsOneWidget);
    expect(find.text('Ready to blast off? 🚀'), findsOneWidget);
    expect(find.text('0%'), findsOneWidget);
  });

  testWidgets('new user sees welcome screen, sets up profile, and starts at 0', (
    tester,
  ) async {
    final store = TaskStore.freshMemory();
    await tester.pumpWidget(TaskBlastApp(store: store));

    // Welcome screen
    expect(find.text('Welcome to'), findsOneWidget);
    expect(find.text('TaskBlast 💥'), findsOneWidget);
    expect(find.text("Let's Go! 🚀"), findsOneWidget);

    await tester.tap(find.byKey(const Key('welcome-lets-go')));
    await tester.pumpAndSettle();

    // Interactive setup step
    expect(find.text('Set Up Your Quest! 🎯'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('onboarding-name')), 'Sam');
    await tester.tap(find.byKey(const Key('avatar-🦊')));
    await tester.pump();

    await tester.tap(find.byKey(const Key('onboarding-finish')));
    await tester.pumpAndSettle();

    // Home screen with 0 progress and 0 missions
    expect(find.text('Hey Sam! 🎯'), findsOneWidget);
    expect(find.text('0%'), findsOneWidget);
    expect(find.text('All clear, Captain! 🌟'), findsOneWidget);
    expect(store.lifetimeCompleted, 0);
    expect(store.streak, 0);
    expect(store.tasks, isEmpty);
  });

  test('cannot delete the last remaining category', () {
    final store = TaskStore.freshMemory();
    while (store.categories.length > 1) {
      expect(store.deleteCategory(store.categories.last.id), 0);
    }
    expect(store.categories.length, 1);
    expect(store.deleteCategory(store.categories.first.id), -2);
    expect(store.categories.length, 1);
  });

  testWidgets(
    'tapping a locked badge shows unlock criteria and tapping anywhere dismisses it',
    (tester) async {
      final store = TaskStore.freshMemory();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: ProfileScreen(store: store)),
        ),
      );

      await tester.drag(find.byType(ListView), const Offset(0, -500));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Task Master'));
      await tester.pumpAndSettle();

      expect(find.text('LOCKED BADGE'), findsOneWidget);
      expect(find.text('HOW TO UNLOCK'), findsOneWidget);
      expect(find.text('Complete 100 missions in total.'), findsOneWidget);
      expect(find.text('Progress: 0 / 100 missions'), findsOneWidget);

      // Tap outside the box (top-left corner of screen) to dismiss.
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();

      expect(find.text('LOCKED BADGE'), findsNothing);

      // Open another locked badge and tap inside the box to dismiss.
      await tester.tap(find.text('Early Bird'));
      await tester.pumpAndSettle();

      expect(
        find.text('Complete any mission before 8:00 AM.'),
        findsOneWidget,
      );

      await tester.tap(find.text('HOW TO UNLOCK'));
      await tester.pumpAndSettle();

      expect(find.text('LOCKED BADGE'), findsNothing);
    },
  );

  test(
    'completing a task due on another day adds to today count, not due day count',
    () {
      final store = TaskStore.freshMemory();
      final today = DateTime.now();
      final tomorrow = today.add(const Duration(days: 1));
      final yesterday = today.subtract(const Duration(days: 1));

      // Task due tomorrow, not done yet -> not in today's progress.
      store.addTask(
        title: 'Future mission',
        categoryId: 'study',
        due: tomorrow,
        priority: Priority.none,
        reminder: false,
      );
      expect(store.todayProgress, (done: 0, total: 0));

      // Complete it today -> counted in today's done & total.
      final futureTaskId = store.tasks.first.id;
      store.toggleTask(futureTaskId);
      expect(store.todayProgress, (done: 1, total: 1));

      // A task due today that was already completed yesterday -> not counted today.
      store.tasks.add(
        Task(
          id: 'done-yesterday',
          title: 'Early completion',
          categoryId: 'study',
          due: DateTime(today.year, today.month, today.day),
          priority: Priority.none,
          reminder: false,
          done: true,
          completedAt: yesterday,
        ),
      );
      expect(store.todayProgress, (done: 1, total: 1));
    },
  );

  testWidgets(
    'completing a task shows a celebratory message banner that auto-dismisses',
    (tester) async {
      await tester.pumpWidget(TaskBlastApp(store: TaskStore.memory()));

      await tester.tap(find.bySemanticsLabel('Mark done').first);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.text('Boom! Mission crushed! 💥'), findsOneWidget);
      expect(find.text('+10 XP'), findsOneWidget);
      expect(find.text('+20 🪙'), findsOneWidget);

      await tester.pumpAndSettle();

      expect(find.text('Boom! Mission crushed! 💥'), findsNothing);
      expect(find.text('+10 XP'), findsNothing);

      // Unchecking does not show the celebration banner.
      await tester.tap(find.bySemanticsLabel('Mark not done').first);
      await tester.pump();
      expect(find.text('+10 XP'), findsNothing);
    },
  );

  test(
    'completing tasks awards coins with bonuses and prevents toggle farming',
    () {
      final store = TaskStore.freshMemory();
      final today = DateTime.now();

      store.addTask(
        title: 'High priority today',
        categoryId: 'study',
        due: today,
        priority: Priority.high,
        reminder: false,
      );
      store.addTask(
        title: 'Low priority today',
        categoryId: 'chores',
        due: today,
        priority: Priority.low,
        reminder: false,
      );

      final firstId = store.tasks
          .firstWhere((t) => t.title == 'High priority today')
          .id;
      final secondId = store.tasks
          .firstWhere((t) => t.title == 'Low priority today')
          .id;

      // High priority (10) + base (5) + on-time (5) = 20 coins.
      expect(store.toggleTask(firstId), 20);
      expect(store.coins, 20);

      // Unchecking reverses the 20 coins; re-checking does not farm extra.
      expect(store.toggleTask(firstId), 0);
      expect(store.coins, 0);
      expect(store.toggleTask(firstId), 20);
      expect(store.coins, 20);

      // Completing the final task due today awards base (5) + on-time (5) + daily 100% bonus (25) = 35.
      expect(store.toggleTask(secondId), 35);
      expect(store.coins, 55);

      // Unchecking reverses both the task coins (10) and the +25 daily bonus (35 total).
      store.toggleTask(secondId);
      expect(store.coins, 20);
      expect(store.toggleTask(secondId), 35);
      expect(store.coins, 55);
    },
  );

  test('shop purchases, equips, and streak freeze protects a 1-day miss', () {
    final store = TaskStore.freshMemory();
    final freeze = shopCatalog.firstWhere((i) => i.id == 'streak_freeze');
    final goldFrame = shopCatalog.firstWhere((i) => i.id == 'frame_gold');

    // Insufficient coins fails cleanly.
    expect(store.purchaseItem(freeze), isFalse);
    expect(store.coins, 0);
    expect(store.streakFreezes, 0);

    // Grant coins and purchase Streak Freeze + Gold Frame.
    store.coins = 160;
    expect(store.purchaseItem(freeze), isTrue);
    expect(store.coins, 85);
    expect(store.streakFreezes, 1);

    expect(store.purchaseItem(goldFrame), isTrue);
    expect(store.coins, 5);
    expect(store.isItemUnlocked(goldFrame), isTrue);
    expect(store.activeFrameId, 'frame_gold');

    // Streak freeze preserves streak across a 2-day gap (1 missed day).
    final today = dateOnly(DateTime.now());
    store.streak = 5;
    store.lastActive = today.subtract(const Duration(days: 2));
    store.addTask(
      title: 'Recovery mission',
      categoryId: 'study',
      due: today,
      priority: Priority.none,
      reminder: false,
    );
    store.toggleTask(store.tasks.first.id);

    expect(store.streak, 6);
    expect(store.streakFreezes, 0);
  });

  testWidgets('tapping CoinPill opens Quest Shop and allows buying items', (
    tester,
  ) async {
    await tester.pumpWidget(TaskBlastApp(store: TaskStore.memory()));

    await tester.tap(find.byType(CoinPill));
    await tester.pumpAndSettle();

    expect(find.text('Quest Shop 🛒'), findsOneWidget);
    expect(find.text('Streak Freeze'), findsOneWidget);
    expect(find.text('Owned: 1'), findsOneWidget);

    await tester.tap(find.text('75 🪙'));
    await tester.pumpAndSettle();

    expect(find.text('Owned: 2'), findsOneWidget);
    expect(find.text('45'), findsOneWidget);
  });

  testWidgets('top-right shop button on Profile opens Quest Shop', (
    tester,
  ) async {
    await tester.pumpWidget(TaskBlastApp(store: TaskStore.memory()));

    await tester.tap(find.byType(AvatarBadge));
    await tester.pumpAndSettle();

    expect(find.text('My Quest Stats 🏆'), findsOneWidget);

    await tester.tap(find.text('🛒'));
    await tester.pumpAndSettle();

    expect(find.text('Quest Shop 🛒'), findsOneWidget);
  });

  testWidgets(
    'buying and equipping a celebration style updates task completion banner',
    (tester) async {
      final store = TaskStore.memory();
      final stars = shopCatalog.firstWhere(
        (i) => i.id == 'celebration_stars',
      );
      expect(store.purchaseItem(stars), isTrue);
      expect(store.activeCelebrationId, 'celebration_stars');

      await tester.pumpWidget(TaskBlastApp(store: store));

      await tester.tap(find.bySemanticsLabel('Mark done').first);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.text('⭐'), findsOneWidget);
      await tester.pumpAndSettle();
    },
  );

  testWidgets('buying and equipping a theme updates the app palette', (
    tester,
  ) async {
    final store = TaskStore.memory();
    store.coins = 300;
    final midnight = shopCatalog.firstWhere((i) => i.id == 'theme_midnight');
    expect(store.purchaseItem(midnight), isTrue);
    expect(store.activeThemeId, 'theme_midnight');

    await tester.pumpWidget(TaskBlastApp(store: store));
    final scaffold = tester.widget<Scaffold>(find.byType(Scaffold).first);
    expect(scaffold.backgroundColor, AppThemePalette.midnight.canvas);
  });

  test('daily login reward follows Option A and grants 1 freeze on Day 7', () {
    final store = TaskStore.freshMemory()..onboardingComplete = true;
    final today = dateOnly(DateTime.now());
    final yesterdayKey = dayKey(today.subtract(const Duration(days: 1)));
    final twoDaysAgoKey = dayKey(today.subtract(const Duration(days: 2)));

    // Day 1 -> +5 coins
    final day1 = store.claimDailyReward();
    expect(day1, (day: 1, coins: 5, freezes: 0));
    expect(store.coins, 5);

    // Same day cannot claim again
    expect(store.claimDailyReward(), (day: 1, coins: 0, freezes: 0));

    // Consecutive Day 2..6 -> 10, 15, 20, 25, 35
    const expected = [10, 15, 20, 25, 35];
    for (var i = 0; i < expected.length; i++) {
      store.lastDailyRewardClaimDate = yesterdayKey;
      final res = store.claimDailyReward();
      expect(res, (day: i + 2, coins: expected[i], freezes: 0));
    }
    expect(store.coins, 110);

    // Consecutive Day 7 -> 1 Streak Freeze (0 coins)
    store.lastDailyRewardClaimDate = yesterdayKey;
    final day7 = store.claimDailyReward();
    expect(day7, (day: 7, coins: 0, freezes: 1));
    expect(store.streakFreezes, 1);

    // Day 8 wraps back to Day 1
    store.lastDailyRewardClaimDate = yesterdayKey;
    expect(store.nextDailyRewardDay, 1);

    // Missing a day (gap > 1) resets to Day 1
    store.dailyRewardDay = 5;
    store.lastDailyRewardClaimDate = twoDaysAgoKey;
    expect(store.nextDailyRewardDay, 1);
  });

  testWidgets('daily reward box appears on launch and claims coins', (
    tester,
  ) async {
    final store = TaskStore.memory()
      ..dailyRewardDay = 0
      ..lastDailyRewardClaimDate = null;

    await tester.pumpWidget(TaskBlastApp(store: store));
    await tester.pumpAndSettle();

    expect(find.text('🎁 DAILY LOGIN REWARD'), findsOneWidget);
    expect(find.text('Day 1 of 7 ✨'), findsOneWidget);
    expect(find.text('Claim +5 🪙!'), findsOneWidget);

    await tester.tap(find.text('Claim +5 🪙!'));
    await tester.pumpAndSettle();

    expect(find.text('🎁 DAILY LOGIN REWARD'), findsNothing);
    expect(store.coins, 125);
    expect(store.canClaimDailyReward, isFalse);
  });

  test('discipline schedule spaces 3h apart and respects 22:00-08:00 quiet hours', () {
    // 20:00 + 3h = 23:00 (quiet) -> shifts to next day 08:00, then 11:00, 14:00
    final evening = DateTime(2026, 12, 25, 20, 0);
    final slots = computeDisciplineSchedule(now: evening, count: 3);
    expect(slots[0], DateTime(2026, 12, 26, 8, 0));
    expect(slots[1], DateTime(2026, 12, 26, 11, 0));
    expect(slots[2], DateTime(2026, 12, 26, 14, 0));

    // 02:00 + 3h = 05:00 (quiet) -> shifts to same morning 08:00
    final night = DateTime(2026, 12, 25, 2, 0);
    final nightSlots = computeDisciplineSchedule(now: night, count: 1);
    expect(nightSlots[0], DateTime(2026, 12, 25, 8, 0));
  });

  testWidgets('Profile screen toggles Discipline Reminders', (tester) async {
    final store = TaskStore.memory();
    expect(store.disciplineRemindersEnabled, isTrue);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: ProfileScreen(store: store)),
      ),
    );

    await tester.drag(find.byType(ListView), const Offset(0, -1000));
    await tester.pumpAndSettle();

    expect(find.text('Discipline Reminders'), findsOneWidget);
    await tester.tap(find.byType(Switch));
    await tester.pump();

    expect(store.disciplineRemindersEnabled, isFalse);
  });

  test('welcome back preserves bestStreak and detects freeze protection', () {
    final today = dateOnly(DateTime.now());
    final twoDaysAgo = today.subtract(const Duration(days: 2));

    // Case 1: Missed a day with no freeze -> freshStart, bestStreak preserved.
    final store1 = TaskStore.freshMemory()
      ..onboardingComplete = true
      ..name = 'Alex'
      ..streak = 9
      ..bestStreak = 9
      ..lastActive = twoDaysAgo;

    expect(store1.pendingWelcomeBack, WelcomeBackKind.freshStart);
    store1.acknowledgeWelcomeBack();
    expect(store1.streak, 0);
    expect(store1.bestStreak, 9);
    expect(store1.pendingWelcomeBack, WelcomeBackKind.none);

    // Case 2: Missed 1 day with a Streak Freeze -> streakSavedByFreeze.
    final store2 = TaskStore.freshMemory()
      ..onboardingComplete = true
      ..name = 'Alex'
      ..streak = 7
      ..bestStreak = 7
      ..streakFreezes = 1
      ..lastActive = twoDaysAgo;

    expect(store2.pendingWelcomeBack, WelcomeBackKind.streakSavedByFreeze);
    store2.acknowledgeWelcomeBack();
    expect(store2.streak, 7);
    expect(store2.pendingWelcomeBack, WelcomeBackKind.none);
  });

  testWidgets('Welcome Back dialog appears before Daily Reward dialog', (
    tester,
  ) async {
    final today = dateOnly(DateTime.now());
    final store = TaskStore.memory()
      ..streak = 6
      ..bestStreak = 6
      ..streakFreezes = 0
      ..lastActive = today.subtract(const Duration(days: 2))
      ..dailyRewardDay = 0
      ..lastDailyRewardClaimDate = null;

    await tester.pumpWidget(TaskBlastApp(store: store));
    await tester.pumpAndSettle();

    expect(find.text('🌱 FRESH START'), findsOneWidget);
    expect(find.text('Welcome Back, Alex!'), findsOneWidget);
    expect(find.text('🎁 DAILY LOGIN REWARD'), findsNothing);

    await tester.tap(find.text('Start Fresh! 🚀'));
    await tester.pumpAndSettle();

    expect(find.text('🌱 FRESH START'), findsNothing);
    expect(find.text('🎁 DAILY LOGIN REWARD'), findsOneWidget);
    expect(store.streak, 0);
    expect(store.bestStreak, 6);
  });

  test('task reminder stores hour/minute and computes trigger timestamp', () {
    final store = TaskStore.freshMemory();
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    store.addTask(
      title: 'Call dentist',
      categoryId: 'health',
      due: tomorrow,
      priority: Priority.medium,
      reminder: true,
      reminderHour: 14,
      reminderMinute: 30,
    );

    final task = store.tasks.first;
    expect(task.reminder, isTrue);
    expect(task.reminderHour, 14);
    expect(task.reminderMinute, 30);

    final trigger = DisciplineNotifications.computeTaskReminderTime(task);
    expect(trigger, DateTime(tomorrow.year, tomorrow.month, tomorrow.day, 14, 30));
  });

  testWidgets('editing username on Profile updates name cleanly', (
    tester,
  ) async {
    await tester.pumpWidget(TaskBlastApp(store: TaskStore.memory()));

    await tester.tap(find.byType(AvatarBadge));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Alex the Great 🌟'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Jordan');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Jordan the Great 🌟'), findsOneWidget);
  });

  testWidgets('Quest Shop lets user change hero name for 0 coins', (
    tester,
  ) async {
    final store = TaskStore.memory()..coins = 0;
    await tester.pumpWidget(TaskBlastApp(store: store));

    await tester.tap(find.byType(CoinPill));
    await tester.pumpAndSettle();

    expect(find.text('Change Hero Name'), findsOneWidget);
    expect(find.text('Current: Alex'), findsOneWidget);

    await tester.tap(find.text('Change Hero Name'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Nova');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(store.name, 'Nova');
    expect(find.text('Current: Nova'), findsOneWidget);
  });

  test('AdService safely no-ops in non-mobile test environment', () async {
    await AdService.initialize();
    expect(AdService.isRewardedReady, isFalse);
    expect(await AdService.showRewardedAd(), isFalse);
  });

  test('rewarded ad coins cap at 10 per day and reset on a new day', () {
    final store = TaskStore.freshMemory();
    expect(store.remainingDailyAdRewards, 10);

    for (var i = 0; i < 10; i++) {
      expect(store.claimAdReward(), 15);
    }
    expect(store.coins, 150);
    expect(store.remainingDailyAdRewards, 0);
    expect(store.canWatchRewardedAd, isFalse);

    // 11th attempt on same day is blocked.
    expect(store.claimAdReward(), 0);
    expect(store.coins, 150);

    // New calendar day resets the 10-ad limit.
    final yesterday = dateOnly(
      DateTime.now(),
    ).subtract(const Duration(days: 1));
    store.lastAdRewardDate = dayKey(yesterday);
    expect(store.remainingDailyAdRewards, 10);
    expect(store.claimAdReward(), 15);
    expect(store.coins, 165);
  });

  testWidgets('Quest Shop shows Watch Ad for Coins card with 10/10 left', (
    tester,
  ) async {
    await tester.pumpWidget(TaskBlastApp(store: TaskStore.memory()));

    await tester.tap(find.byType(CoinPill));
    await tester.pumpAndSettle();

    expect(find.text('Watch Ad for Coins'), findsOneWidget);
    expect(find.text('10/10 left today'), findsOneWidget);
    expect(find.text('+15 🪙'), findsOneWidget);
  });

  test('claimDailyReward(doubled: true) doubles Days 1-6 and keeps Day 7 at 1 freeze', () {
    final store = TaskStore.freshMemory()..onboardingComplete = true;
    final yesterdayKey = dayKey(
      dateOnly(DateTime.now()).subtract(const Duration(days: 1)),
    );

    final day1 = store.claimDailyReward(doubled: true);
    expect(day1, (day: 1, coins: 10, freezes: 0));
    expect(store.coins, 10);

    store.dailyRewardDay = 6;
    store.lastDailyRewardClaimDate = yesterdayKey;
    final day7 = store.claimDailyReward(doubled: true);
    expect(day7, (day: 7, coins: 0, freezes: 1));
    expect(store.streakFreezes, 1);
  });

  testWidgets('Quest Shop opens and closes cleanly with NativeAd disabled in tests', (
    tester,
  ) async {
    await tester.pumpWidget(TaskBlastApp(store: TaskStore.memory()));

    await tester.tap(find.byType(CoinPill));
    await tester.pumpAndSettle();
    expect(find.text('Quest Shop 🛒'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.arrow_back_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Quest Shop 🛒'), findsNothing);
  });
}
