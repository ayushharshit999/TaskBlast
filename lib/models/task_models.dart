import 'package:flutter/material.dart';

enum Priority {
  none,
  low,
  medium,
  high;

  String get label => switch (this) {
    Priority.none => '',
    Priority.low => 'Low 🌱',
    Priority.medium => 'Medium ⭐',
    Priority.high => 'High 🔥',
  };

  static Priority parse(String value) =>
      Priority.values.firstWhere((item) => item.name == value);
}

class TaskCategory {
  const TaskCategory({
    required this.id,
    required this.name,
    required this.emoji,
    required this.color,
  });

  final String id;
  final String name;
  final String emoji;
  final Color color;

  String get chipLabel => '$name $emoji';

  TaskCategory copyWith({String? name, String? emoji, Color? color}) {
    return TaskCategory(
      id: id,
      name: name ?? this.name,
      emoji: emoji ?? this.emoji,
      color: color ?? this.color,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'emoji': emoji,
    'color': color.toARGB32(),
  };

  factory TaskCategory.fromJson(Map<String, dynamic> json) {
    return TaskCategory(
      id: json['id'] as String,
      name: json['name'] as String,
      emoji: json['emoji'] as String,
      color: Color((json['color'] as num).toInt()),
    );
  }
}

class Task {
  const Task({
    required this.id,
    required this.title,
    required this.categoryId,
    required this.due,
    this.priority = Priority.none,
    this.reminder = false,
    this.reminderHour,
    this.reminderMinute,
    this.done = false,
    this.completedAt,
    this.earnedCoins = 0,
  });

  final String id;
  final String title;
  final String categoryId;
  final DateTime due;
  final Priority priority;
  final bool reminder;
  final int? reminderHour;
  final int? reminderMinute;
  final bool done;
  final DateTime? completedAt;
  final int earnedCoins;

  Task copyWith({
    String? title,
    String? categoryId,
    DateTime? due,
    Priority? priority,
    bool? reminder,
    int? reminderHour,
    int? reminderMinute,
    bool clearReminderTime = false,
    bool? done,
    DateTime? completedAt,
    bool clearCompletedAt = false,
    int? earnedCoins,
  }) {
    return Task(
      id: id,
      title: title ?? this.title,
      categoryId: categoryId ?? this.categoryId,
      due: due ?? this.due,
      priority: priority ?? this.priority,
      reminder: reminder ?? this.reminder,
      reminderHour: clearReminderTime
          ? null
          : reminderHour ?? this.reminderHour,
      reminderMinute: clearReminderTime
          ? null
          : reminderMinute ?? this.reminderMinute,
      done: done ?? this.done,
      completedAt: clearCompletedAt ? null : completedAt ?? this.completedAt,
      earnedCoins: earnedCoins ?? this.earnedCoins,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'categoryId': categoryId,
    'due': dayKey(due),
    'priority': priority.name,
    'reminder': reminder,
    'reminderHour': reminderHour,
    'reminderMinute': reminderMinute,
    'done': done,
    'completedAt': completedAt?.toIso8601String(),
    'earnedCoins': earnedCoins,
  };

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'] as String,
      title: json['title'] as String,
      categoryId: json['categoryId'] as String,
      due: dateFromKey(json['due'] as String),
      priority: Priority.parse(json['priority'] as String),
      reminder: json['reminder'] as bool? ?? false,
      reminderHour: (json['reminderHour'] as num?)?.toInt(),
      reminderMinute: (json['reminderMinute'] as num?)?.toInt(),
      done: json['done'] as bool? ?? false,
      completedAt: json['completedAt'] == null
          ? null
          : DateTime.parse(json['completedAt'] as String),
      earnedCoins: (json['earnedCoins'] as num?)?.toInt() ?? 0,
    );
  }
}

DateTime dateOnly(DateTime value) => DateTime(value.year, value.month, value.day);

bool isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

String dayKey(DateTime value) {
  final day = dateOnly(value);
  final month = day.month.toString().padLeft(2, '0');
  final date = day.day.toString().padLeft(2, '0');
  return '${day.year}-$month-$date';
}

DateTime dateFromKey(String key) {
  final parts = key.split('-');
  return DateTime(
    int.parse(parts[0]),
    int.parse(parts[1]),
    int.parse(parts[2]),
  );
}

String prettyDate(DateTime value) {
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  return '${months[value.month - 1]} ${value.day}';
}

int percentOf(int done, int total) {
  if (total == 0) return 0;
  return (done / total * 100).round();
}

/// Computes coins earned for completing [task] at [completedAt].
int coinRewardForTask(Task task, DateTime completedAt) {
  var reward = 5;
  if (task.priority == Priority.medium) {
    reward += 5;
  } else if (task.priority == Priority.high) {
    reward += 10;
  }
  if (!dateOnly(completedAt).isAfter(dateOnly(task.due))) {
    reward += 5;
  }
  return reward;
}

String rankFor(int level) {
  if (level >= 20) return 'Quest Legend';
  if (level >= 12) return 'Quest Journeyman';
  if (level >= 6) return 'Quest Explorer';
  return 'Quest Rookie';
}
