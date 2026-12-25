import 'package:flutter/services.dart';
import 'package:to_do_list/data/task_store.dart';
import 'package:to_do_list/models/task_models.dart';

/// Computes up to [count] 3-hour inactivity notification timestamps starting
/// from [now], shifting any slot that falls in quiet hours (22:00–08:00)
/// to 08:00 AM.
List<DateTime> computeDisciplineSchedule({
  required DateTime now,
  int count = 12,
}) {
  final slots = <DateTime>[];
  var cursor = now;

  for (var i = 0; i < count; i++) {
    var next = cursor.add(const Duration(hours: 3));
    if (next.hour >= 22) {
      next = DateTime(next.year, next.month, next.day + 1, 8, 0);
    } else if (next.hour < 8) {
      next = DateTime(next.year, next.month, next.day, 8, 0);
    }
    slots.add(next);
    cursor = next;
  }
  return slots;
}

/// Returns rotating discipline & quest-themed notification copy.
List<({String title, String body})> disciplineMessages(int streak) {
  final streakLine = streak > 0
      ? 'Protect your $streak-day streak! 5 minutes of focus now 🔥'
      : 'Start a fresh streak today! Knock out 1 quick mission 🔥';
  return [
    (
      title: 'Stay Locked In! ⚡',
      body: 'Discipline beats motivation. Knock out 1 mission right now!',
    ),
    (
      title: 'Missions Waiting, Captain 🚀',
      body: '3 hours flew by — pick your easiest task and blast it!',
    ),
    (
      title: 'Keep the Momentum! 🔥',
      body: streakLine,
    ),
    (
      title: 'Small Wins Build Legends 💥',
      body: 'Future you will thank present you. Complete 1 task for +XP & 🪙!',
    ),
    (
      title: 'Focus Check-In 🎯',
      body: 'One completed mission gets you closer to your daily bonus!',
    ),
    (
      title: 'Time to Blast Off! 🌟',
      body: 'Open TaskBlast and clear one item off your list!',
    ),
  ];
}

abstract final class DisciplineNotifications {
  static const _channel = MethodChannel(
    'com.ayushharshit999.taskblast/notifications',
  );

  static Future<void> sync(
    TaskStore store, {
    bool requestPermission = false,
  }) async {
    if (!store.onboardingComplete || !store.disciplineRemindersEnabled) {
      await cancelAll();
      return;
    }

    final slots = computeDisciplineSchedule(now: DateTime.now());
    final copy = disciplineMessages(store.streak);
    final items = [
      for (var i = 0; i < slots.length; i++)
        {
          'id': 100 + i,
          'triggerAtMillis': slots[i].millisecondsSinceEpoch,
          'title': copy[i % copy.length].title,
          'body': copy[i % copy.length].body,
        },
    ];

    try {
      await _channel.invokeMethod<void>('scheduleAll', {
        'requestPermission': requestPermission,
        'items': items,
      });
    } on MissingPluginException {
      // No-op on platforms without native Android notification channel (e.g., tests).
    } catch (_) {
      // Ignore scheduling errors.
    }
  }

  static Future<void> cancelAll() async {
    try {
      await _channel.invokeMethod<void>('cancelAll');
    } on MissingPluginException {
      // No-op in tests / unsupported platforms.
    } catch (_) {
      // Ignore cancellation errors.
    }
  }

  static Future<void> syncTaskReminders(
    TaskStore store, {
    bool requestPermission = false,
  }) async {
    final now = DateTime.now();
    final items = <Map<String, Object>>[];
    for (final task in store.tasks) {
      if (task.done || !task.reminder) continue;
      final trigger = computeTaskReminderTime(task);
      if (!trigger.isAfter(now)) continue;
      items.add({
        'id': 1000 + (task.id.hashCode.abs() % 100000),
        'triggerAtMillis': trigger.millisecondsSinceEpoch,
        'title': 'Mission Reminder ⏰',
        'body': task.title,
      });
    }

    try {
      await _channel.invokeMethod<void>('scheduleTasks', {
        'requestPermission': requestPermission && items.isNotEmpty,
        'items': items,
      });
    } on MissingPluginException {
      // No-op in tests / unsupported platforms.
    } catch (_) {
      // Ignore errors.
    }
  }

  static DateTime computeTaskReminderTime(Task task) {
    return DateTime(
      task.due.year,
      task.due.month,
      task.due.day,
      task.reminderHour ?? 9,
      task.reminderMinute ?? 0,
    );
  }
}
