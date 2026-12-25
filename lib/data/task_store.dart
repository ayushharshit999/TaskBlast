import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:to_do_list/models/shop_models.dart';
import 'package:to_do_list/models/task_models.dart';
import 'package:to_do_list/theme/app_colors.dart';

class RemovedTask {
  const RemovedTask(this.task, this.index);

  final Task task;
  final int index;
}

enum WelcomeBackKind { none, streakSavedByFreeze, freshStart }

class TaskStore extends ChangeNotifier {
  TaskStore.memory() : _prefs = null {
    onboardingComplete = true;
    _seed();
  }

  TaskStore.freshMemory() : _prefs = null {
    _initFresh();
  }

  TaskStore._(this._prefs);

  static const _storageKey = 'taskblast.state.v3';

  final SharedPreferences? _prefs;

  bool onboardingComplete = false;
  String name = '';
  String avatar = '😄';
  int lifetimeBonus = 0;
  int studyBonus = 0;
  int streak = 0;
  int bestStreak = 0;
  DateTime? lastActive;
  String? lastWelcomeBackDate;
  bool earlyBird = false;
  int coins = 0;
  String? lastDailyBonusDate;
  int streakFreezes = 0;
  final List<String> unlockedItemIds = [];
  String activeFrameId = defaultFrameId;
  String activeCelebrationId = defaultCelebrationId;
  String activeThemeId = defaultThemeId;
  int dailyRewardDay = 0;
  String? lastDailyRewardClaimDate;
  String? lastAdRewardDate;
  int dailyAdRewardsUsed = 0;
  bool disciplineRemindersEnabled = true;
  int _idCounter = 0;
  final Map<String, int> dailyCounts = {};
  final List<TaskCategory> categories = [];
  final List<Task> tasks = [];

  static Future<TaskStore> load() async {
    final prefs = await SharedPreferences.getInstance();
    final store = TaskStore._(prefs);
    final raw = prefs.getString(_storageKey);
    if (raw == null) {
      store._initFresh();
      await store._save();
    } else {
      store._read(raw);
    }
    return store;
  }

  int get lifetimeCompleted =>
      lifetimeBonus + tasks.where((task) => task.done).length;

  int get level => 1 + lifetimeCompleted ~/ 10;

  /// XP within the current level (0–9).
  int get xpInLevel => lifetimeCompleted % 10;

  /// XP required to reach the next level (always 10).
  int get xpToNextLevel => 10;

  int get studyCompleted =>
      studyBonus +
      tasks.where((task) => task.done && task.categoryId == 'study').length;

  int get choresCompleted =>
      tasks.where((task) => task.done && task.categoryId == 'chores').length;

  ({int done, int total}) get todayProgress {
    final today = dateOnly(DateTime.now());
    bool countsForToday(Task task) {
      if (task.done) {
        final completedDay = task.completedAt ?? task.due;
        return isSameDay(completedDay, today);
      }
      return isSameDay(task.due, today);
    }

    final todays = tasks.where(countsForToday);
    return (
      done: todays.where((task) => task.done).length,
      total: todays.length,
    );
  }

  /// Completion rate (0–100) across all tasks.
  int get completionRate {
    final total = tasks.length;
    if (total == 0) return 0;
    final done = tasks.where((task) => task.done).length;
    return (done / total * 100).round();
  }

  TaskCategory categoryById(String id) {
    return categories.firstWhere(
      (category) => category.id == id,
      orElse: () => categories.first,
    );
  }

  List<Task> tasksFor(String? categoryId) {
    if (categoryId == null) return List.unmodifiable(tasks);
    return tasks.where((task) => task.categoryId == categoryId).toList();
  }

  List<({DateTime day, String label, int count})> weekCounts() {
    final today = dateOnly(DateTime.now());
    final monday = today.subtract(Duration(days: today.weekday - 1));
    const labels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    return [
      for (var index = 0; index < 7; index++)
        (
          day: monday.add(Duration(days: index)),
          label: labels[index],
          count: dailyCounts[dayKey(monday.add(Duration(days: index)))] ?? 0,
        ),
    ];
  }

  void setName(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty || trimmed == name) return;
    name = trimmed;
    _persist();
  }

  void setDisciplineReminders(bool enabled) {
    if (disciplineRemindersEnabled == enabled) return;
    disciplineRemindersEnabled = enabled;
    _persist();
  }

  void setAvatar(String value) {
    if (value == avatar) return;
    avatar = value;
    _persist();
  }

  void completeOnboarding({
    required String name,
    required String avatar,
    required List<TaskCategory> selectedCategories,
  }) {
    final trimmed = name.trim();
    this.name = trimmed.isEmpty ? 'Explorer' : trimmed;
    this.avatar = avatar;
    categories
      ..clear()
      ..addAll(
        selectedCategories.isEmpty ? _defaultCategories() : selectedCategories,
      );
    onboardingComplete = true;
    _persist();
  }

  void addTask({
    required String title,
    required String categoryId,
    required DateTime due,
    required Priority priority,
    required bool reminder,
    int? reminderHour,
    int? reminderMinute,
  }) {
    tasks.insert(
      0,
      Task(
        id: _newId('task'),
        title: title.trim(),
        categoryId: categoryId,
        due: dateOnly(due),
        priority: priority,
        reminder: reminder,
        reminderHour: reminder ? reminderHour : null,
        reminderMinute: reminder ? reminderMinute : null,
      ),
    );
    _persist();
  }

  void updateCategory({
    required String id,
    required String name,
    required String emoji,
    required Color color,
  }) {
    final index = categories.indexWhere((c) => c.id == id);
    if (index == -1) return;
    categories[index] = categories[index].copyWith(
      name: name.trim(),
      emoji: emoji,
      color: color,
    );
    _persist();
  }

  /// Returns 0 if deleted, >0 if tasks still use it, -1 if not found,
  /// or -2 if it is the last remaining category.
  int deleteCategory(String id) {
    final index = categories.indexWhere((c) => c.id == id);
    if (index == -1) return -1;
    if (categories.length <= 1) return -2;
    final inUse = tasks.where((t) => t.categoryId == id).length;
    if (inUse > 0) return inUse;
    categories.removeAt(index);
    _persist();
    return 0;
  }

  void addCategory({
    required String name,
    required String emoji,
    required Color color,
  }) {
    categories.add(
      TaskCategory(
        id: _newId('cat'),
        name: name.trim(),
        emoji: emoji,
        color: color,
      ),
    );
    _persist();
  }

  int toggleTask(String id) {
    final index = tasks.indexWhere((task) => task.id == id);
    if (index == -1) return 0;
    final task = tasks[index];
    var earned = 0;
    if (task.done) {
      if (task.completedAt != null) _bumpDay(task.completedAt!, -1);
      coins = (coins - task.earnedCoins).clamp(0, 1 << 30);
      tasks[index] = task.copyWith(
        done: false,
        clearCompletedAt: true,
        earnedCoins: 0,
      );
      final todayKey = dayKey(DateTime.now());
      final progress = todayProgress;
      if (lastDailyBonusDate == todayKey &&
          (progress.total == 0 || progress.done < progress.total)) {
        lastDailyBonusDate = null;
        coins = (coins - 25).clamp(0, 1 << 30);
      }
    } else {
      final when = DateTime.now();
      final taskReward = coinRewardForTask(task, when);
      tasks[index] = task.copyWith(
        done: true,
        completedAt: when,
        earnedCoins: taskReward,
      );
      _bumpDay(when, 1);
      if (when.hour < 8) earlyBird = true;
      _extendStreak(dateOnly(when));

      earned = taskReward;
      final todayKey = dayKey(when);
      final progress = todayProgress;
      if (lastDailyBonusDate != todayKey &&
          progress.total > 0 &&
          progress.done == progress.total) {
        lastDailyBonusDate = todayKey;
        earned += 25;
      }
      coins += earned;
    }
    _persist();
    return earned;
  }

  void updateTask({
    required String id,
    required String title,
    required String categoryId,
    required DateTime due,
    required Priority priority,
    required bool reminder,
    int? reminderHour,
    int? reminderMinute,
  }) {
    final index = tasks.indexWhere((task) => task.id == id);
    if (index == -1) return;
    tasks[index] = tasks[index].copyWith(
      title: title.trim(),
      categoryId: categoryId,
      due: dateOnly(due),
      priority: priority,
      reminder: reminder,
      reminderHour: reminder ? reminderHour : null,
      reminderMinute: reminder ? reminderMinute : null,
      clearReminderTime: !reminder,
    );
    _persist();
  }

  RemovedTask? deleteTask(String id) {
    final index = tasks.indexWhere((task) => task.id == id);
    if (index == -1) return null;
    final task = tasks.removeAt(index);
    if (task.done && task.completedAt != null) {
      _bumpDay(task.completedAt!, -1);
    }
    _persist();
    return RemovedTask(task, index);
  }

  void restoreTask(RemovedTask removed) {
    final index = removed.index.clamp(0, tasks.length);
    tasks.insert(index, removed.task);
    if (removed.task.done && removed.task.completedAt != null) {
      _bumpDay(removed.task.completedAt!, 1);
    }
    _persist();
  }

  WelcomeBackKind get pendingWelcomeBack {
    if (!onboardingComplete || lastActive == null || streak <= 0) {
      return WelcomeBackKind.none;
    }
    final today = dateOnly(DateTime.now());
    if (lastWelcomeBackDate == dayKey(today)) return WelcomeBackKind.none;
    final gap = today.difference(dateOnly(lastActive!)).inDays;
    if (gap == 2 && streakFreezes > 0) {
      return WelcomeBackKind.streakSavedByFreeze;
    }
    if (gap >= 2) return WelcomeBackKind.freshStart;
    return WelcomeBackKind.none;
  }

  void acknowledgeWelcomeBack() {
    final kind = pendingWelcomeBack;
    if (kind == WelcomeBackKind.none) return;
    lastWelcomeBackDate = dayKey(DateTime.now());
    if (kind == WelcomeBackKind.freshStart) {
      if (streak > bestStreak) bestStreak = streak;
      streak = 0;
    }
    _persist();
  }

  static const dailyRewardCoins = <int>[5, 10, 15, 20, 25, 35, 0];
  static const maxDailyAdRewards = 10;
  static const adRewardCoins = 15;

  int get remainingDailyAdRewards {
    final todayKey = dayKey(DateTime.now());
    if (lastAdRewardDate != todayKey) return maxDailyAdRewards;
    return (maxDailyAdRewards - dailyAdRewardsUsed).clamp(0, maxDailyAdRewards);
  }

  bool get canWatchRewardedAd => remainingDailyAdRewards > 0;

  int claimAdReward() {
    final todayKey = dayKey(DateTime.now());
    if (lastAdRewardDate != todayKey) {
      lastAdRewardDate = todayKey;
      dailyAdRewardsUsed = 0;
    }
    if (dailyAdRewardsUsed >= maxDailyAdRewards) return 0;
    dailyAdRewardsUsed += 1;
    coins += adRewardCoins;
    _persist();
    return adRewardCoins;
  }

  bool get canClaimDailyReward =>
      onboardingComplete &&
      lastDailyRewardClaimDate != dayKey(DateTime.now());

  int get nextDailyRewardDay {
    if (lastDailyRewardClaimDate == null) return 1;
    final today = dateOnly(DateTime.now());
    final last = dateFromKey(lastDailyRewardClaimDate!);
    final gap = today.difference(last).inDays;
    if (gap == 0) return dailyRewardDay.clamp(1, 7);
    if (gap == 1) return dailyRewardDay >= 7 ? 1 : dailyRewardDay + 1;
    return 1;
  }

  ({int day, int coins, int freezes}) claimDailyReward({bool doubled = false}) {
    if (!canClaimDailyReward) {
      return (day: dailyRewardDay, coins: 0, freezes: 0);
    }
    final day = nextDailyRewardDay;
    final rewardCoins = dailyRewardCoins[day - 1] * (doubled ? 2 : 1);
    final rewardFreezes = day == 7 ? 1 : 0;
    coins += rewardCoins;
    streakFreezes += rewardFreezes;
    dailyRewardDay = day;
    lastDailyRewardClaimDate = dayKey(DateTime.now());
    _persist();
    return (day: day, coins: rewardCoins, freezes: rewardFreezes);
  }

  bool isItemUnlocked(ShopItem item) =>
      item.price == 0 || unlockedItemIds.contains(item.id);

  bool purchaseItem(ShopItem item) {
    if (coins < item.price) return false;
    if (item.category == ShopCategory.powerUp) {
      coins -= item.price;
      if (item.id == 'streak_freeze') {
        streakFreezes += 1;
      }
      _persist();
      return true;
    }

    if (isItemUnlocked(item)) return false;
    coins -= item.price;
    unlockedItemIds.add(item.id);
    if (item.category == ShopCategory.avatar) {
      avatar = item.emoji;
    } else if (item.category == ShopCategory.frame) {
      activeFrameId = item.id;
    } else if (item.category == ShopCategory.celebration) {
      activeCelebrationId = item.id;
    } else if (item.category == ShopCategory.theme) {
      activeThemeId = item.id;
    }
    _persist();
    return true;
  }

  void equipItem(ShopItem item) {
    if (!isItemUnlocked(item)) return;
    if (item.category == ShopCategory.avatar) {
      if (avatar == item.emoji) return;
      avatar = item.emoji;
    } else if (item.category == ShopCategory.frame) {
      if (activeFrameId == item.id) return;
      activeFrameId = item.id;
    } else if (item.category == ShopCategory.celebration) {
      if (activeCelebrationId == item.id) return;
      activeCelebrationId = item.id;
    } else if (item.category == ShopCategory.theme) {
      if (activeThemeId == item.id) return;
      activeThemeId = item.id;
    } else {
      return;
    }
    _persist();
  }

  void _extendStreak(DateTime day) {
    final previous = lastActive;
    if (previous == null) {
      streak = 1;
    } else {
      final gap = day.difference(dateOnly(previous)).inDays;
      if (gap == 1) {
        streak += 1;
      } else if (gap == 2 && streakFreezes > 0) {
        streakFreezes -= 1;
        streak += 1;
      } else if (gap > 1) {
        streak = 1;
      }
    }
    if (streak > bestStreak) bestStreak = streak;
    lastActive = day;
  }

  void _bumpDay(DateTime when, int delta) {
    final key = dayKey(when);
    final next = (dailyCounts[key] ?? 0) + delta;
    if (next <= 0) {
      dailyCounts.remove(key);
    } else {
      dailyCounts[key] = next;
    }
  }

  void _initFresh() {
    onboardingComplete = false;
    name = '';
    avatar = '😄';
    lifetimeBonus = 0;
    studyBonus = 0;
    streak = 0;
    bestStreak = 0;
    lastActive = null;
    lastWelcomeBackDate = null;
    earlyBird = false;
    coins = 0;
    lastDailyBonusDate = null;
    streakFreezes = 0;
    unlockedItemIds.clear();
    activeFrameId = defaultFrameId;
    activeCelebrationId = defaultCelebrationId;
    activeThemeId = defaultThemeId;
    dailyRewardDay = 0;
    lastDailyRewardClaimDate = null;
    lastAdRewardDate = null;
    dailyAdRewardsUsed = 0;
    disciplineRemindersEnabled = true;
    dailyCounts.clear();
    categories
      ..clear()
      ..addAll(_defaultCategories());
    tasks.clear();
  }

  List<TaskCategory> defaultCategories() => _defaultCategories();

  void _seed() {
    name = 'Alex';
    lifetimeBonus = 105;
    studyBonus = 4;
    streak = 12;
    bestStreak = 12;
    lastActive = dateOnly(DateTime.now());
    lastWelcomeBackDate = null;
    earlyBird = true;
    coins = 120;
    lastDailyBonusDate = null;
    streakFreezes = 1;
    unlockedItemIds.clear();
    activeFrameId = defaultFrameId;
    activeCelebrationId = defaultCelebrationId;
    activeThemeId = defaultThemeId;
    dailyRewardDay = 1;
    lastDailyRewardClaimDate = dayKey(DateTime.now());
    lastAdRewardDate = null;
    dailyAdRewardsUsed = 0;
    disciplineRemindersEnabled = true;
    dailyCounts
      ..clear()
      ..addAll(_sampleWeek());
    categories
      ..clear()
      ..addAll(_defaultCategories());
    tasks
      ..clear()
      ..addAll(_sampleTasks());
  }

  Map<String, int> _sampleWeek() {
    final today = dateOnly(DateTime.now());
    final monday = today.subtract(Duration(days: today.weekday - 1));
    const counts = [4, 6, 7, 5, 8, 3, 2];
    return {
      for (var index = 0; index < counts.length; index++)
        dayKey(monday.add(Duration(days: index))): counts[index],
    };
  }

  List<TaskCategory> _defaultCategories() {
    return const [
      TaskCategory(
        id: 'study',
        name: 'Study',
        emoji: '📚',
        color: AppColors.studyAccent,
      ),
      TaskCategory(
        id: 'creative',
        name: 'Creative',
        emoji: '🎨',
        color: AppColors.creativeAccent,
      ),
      TaskCategory(
        id: 'chores',
        name: 'Chores',
        emoji: '🧹',
        color: AppColors.choresAccent,
      ),
      TaskCategory(
        id: 'health',
        name: 'Health',
        emoji: '❤️',
        color: AppColors.healthAccent,
      ),
      TaskCategory(
        id: 'personal',
        name: 'Personal',
        emoji: '🌟',
        color: AppColors.personalAccent,
      ),
    ];
  }

  List<Task> _sampleTasks() {
    final today = dateOnly(DateTime.now());
    final doneAt = DateTime(today.year, today.month, today.day, 9);
    Task item({
      required String id,
      required String title,
      required String categoryId,
      Priority priority = Priority.none,
      bool done = false,
      bool reminder = false,
    }) {
      return Task(
        id: id,
        title: title,
        categoryId: categoryId,
        due: today,
        priority: priority,
        reminder: reminder,
        done: done,
        completedAt: done ? doneAt : null,
      );
    }

    return [
      item(
        id: 't1',
        title: 'Finish math worksheet',
        categoryId: 'study',
        priority: Priority.high,
      ),
      item(
        id: 't2',
        title: 'Read chapter 4',
        categoryId: 'study',
        priority: Priority.medium,
        done: true,
      ),
      item(
        id: 't5',
        title: 'Practice guitar chords 🎸',
        categoryId: 'creative',
        priority: Priority.medium,
        done: true,
        reminder: true,
      ),
      item(
        id: 't6',
        title: 'Beat the bonus level with a friend',
        categoryId: 'personal',
        priority: Priority.high,
        done: true,
      ),
      item(
        id: 't4',
        title: 'Walk sparky 🐕',
        categoryId: 'chores',
        priority: Priority.low,
      ),
      item(
        id: 't3',
        title: 'Clean my room',
        categoryId: 'chores',
        done: true,
      ),
      item(
        id: 't7',
        title: 'Go for a 20-min run 🏃',
        categoryId: 'health',
      ),
      item(
        id: 't8',
        title: 'Sketch a comic page',
        categoryId: 'creative',
        priority: Priority.medium,
        done: true,
      ),
    ];
  }

  void _read(String raw) {
    final json = jsonDecode(raw) as Map<String, dynamic>;
    onboardingComplete = json['onboardingComplete'] as bool? ?? true;
    name = json['name'] as String? ?? 'Explorer';
    avatar = json['avatar'] as String? ?? '😄';
    lifetimeBonus = (json['lifetimeBonus'] as num?)?.toInt() ?? 0;
    studyBonus = (json['studyBonus'] as num?)?.toInt() ??
        (json['schoolBonus'] as num?)?.toInt() ?? 0;
    streak = (json['streak'] as num?)?.toInt() ?? 0;
    bestStreak = math.max((json['bestStreak'] as num?)?.toInt() ?? 0, streak);
    lastActive = json['lastActive'] == null
        ? null
        : dateFromKey(json['lastActive'] as String);
    lastWelcomeBackDate = json['lastWelcomeBackDate'] as String?;
    earlyBird = json['earlyBird'] as bool? ?? false;
    coins = (json['coins'] as num?)?.toInt() ?? 0;
    lastDailyBonusDate = json['lastDailyBonusDate'] as String?;
    streakFreezes = (json['streakFreezes'] as num?)?.toInt() ?? 0;
    unlockedItemIds
      ..clear()
      ..addAll(
        (json['unlockedItemIds'] as List<dynamic>? ?? [])
            .map((e) => e as String),
      );
    activeFrameId = json['activeFrameId'] as String? ?? defaultFrameId;
    activeCelebrationId =
        json['activeCelebrationId'] as String? ?? defaultCelebrationId;
    activeThemeId = json['activeThemeId'] as String? ?? defaultThemeId;
    dailyRewardDay = (json['dailyRewardDay'] as num?)?.toInt() ?? 0;
    lastDailyRewardClaimDate = json['lastDailyRewardClaimDate'] as String?;
    lastAdRewardDate = json['lastAdRewardDate'] as String?;
    dailyAdRewardsUsed = (json['dailyAdRewardsUsed'] as num?)?.toInt() ?? 0;
    disciplineRemindersEnabled =
        json['disciplineRemindersEnabled'] as bool? ?? true;
    dailyCounts
      ..clear()
      ..addAll(
        (json['dailyCounts'] as Map<String, dynamic>? ?? {}).map(
          (key, value) => MapEntry(key, (value as num).toInt()),
        ),
      );
    categories
      ..clear()
      ..addAll(
        (json['categories'] as List<dynamic>? ?? []).map(
          (item) => TaskCategory.fromJson(item as Map<String, dynamic>),
        ),
      );
    tasks
      ..clear()
      ..addAll(
        (json['tasks'] as List<dynamic>? ?? []).map(
          (item) => Task.fromJson(item as Map<String, dynamic>),
        ),
      );
    if (categories.isEmpty) categories.addAll(_defaultCategories());
  }

  void _persist() {
    notifyListeners();
    _save();
  }

  Future<void> _save() async {
    final prefs = _prefs;
    if (prefs == null) return;
    await prefs.setString(_storageKey, jsonEncode(_toJson()));
  }

  Map<String, dynamic> _toJson() => {
    'onboardingComplete': onboardingComplete,
    'name': name,
    'avatar': avatar,
    'lifetimeBonus': lifetimeBonus,
    'studyBonus': studyBonus,
    'streak': streak,
    'bestStreak': bestStreak,
    'lastActive': lastActive == null ? null : dayKey(lastActive!),
    'lastWelcomeBackDate': lastWelcomeBackDate,
    'earlyBird': earlyBird,
    'coins': coins,
    'lastDailyBonusDate': lastDailyBonusDate,
    'streakFreezes': streakFreezes,
    'unlockedItemIds': unlockedItemIds,
    'activeFrameId': activeFrameId,
    'activeCelebrationId': activeCelebrationId,
    'activeThemeId': activeThemeId,
    'dailyRewardDay': dailyRewardDay,
    'lastDailyRewardClaimDate': lastDailyRewardClaimDate,
    'lastAdRewardDate': lastAdRewardDate,
    'dailyAdRewardsUsed': dailyAdRewardsUsed,
    'disciplineRemindersEnabled': disciplineRemindersEnabled,
    'dailyCounts': dailyCounts,
    'categories': categories.map((category) => category.toJson()).toList(),
    'tasks': tasks.map((task) => task.toJson()).toList(),
  };

  String _newId(String prefix) =>
      '$prefix-${DateTime.now().microsecondsSinceEpoch}-${_idCounter++}';
}
