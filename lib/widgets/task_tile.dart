import 'package:flutter/material.dart';
import 'package:to_do_list/models/task_models.dart';
import 'package:to_do_list/theme/app_colors.dart';

class TaskTile extends StatelessWidget {
  const TaskTile({
    super.key,
    required this.task,
    required this.category,
    required this.onToggle,
    this.onTap,
  });

  final Task task;
  final TaskCategory category;
  final VoidCallback onToggle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final palette = AppThemePalette.of(context);
    final cardBg = task.done
        ? palette.surface
        : palette.isDark
        ? Color.alphaBlend(
            category.color.withValues(alpha: 0.20),
            palette.surface,
          )
        : AppColors.categoryBg(category.color);

    final dueLabel = isSameDay(task.due, DateTime.now())
        ? ''
        : ' · ${prettyDate(task.due)}';
    final reminderLabel =
        (task.reminder && !task.done && task.reminderHour != null)
        ? ' · ⏰ ${TimeOfDay(hour: task.reminderHour!, minute: task.reminderMinute ?? 0).format(context)}'
        : '';

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
        constraints: const BoxConstraints(minHeight: 78),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: palette.ink, width: 2),
          boxShadow: [
            BoxShadow(
              color: palette.ink,
              offset: const Offset(0, 4),
              blurRadius: 0,
            ),
          ],
        ),
        child: Row(
          children: [
            _CheckBox(
              done: task.done,
              color: category.color,
              borderColor: palette.ink,
              onTap: onToggle,
              label: task.done ? 'Mark not done' : 'Mark done',
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    task.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.body.copyWith(
                      decoration: task.done ? TextDecoration.lineThrough : null,
                      decorationThickness: 2,
                      color: task.done ? palette.muted : palette.ink,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${category.emoji} ${category.name}$dueLabel$reminderLabel',
                    style: AppText.greeting.copyWith(
                      fontSize: 13,
                      color: palette.muted,
                    ),
                  ),
                ],
              ),
            ),
            if (task.priority != Priority.none) ...[
              const SizedBox(width: 8),
              _PriorityBadge(priority: task.priority),
            ],
          ],
        ),
      ),
    );
  }
}

class _PriorityBadge extends StatelessWidget {
  const _PriorityBadge({required this.priority});

  final Priority priority;

  @override
  Widget build(BuildContext context) {
    final (bg, textColor) = switch (priority) {
      Priority.high   => (AppColors.priorityHighBg, AppColors.priorityHighText),
      Priority.medium => (AppColors.priorityMedBg, AppColors.priorityMedText),
      Priority.low    => (AppColors.priorityLowBg, AppColors.priorityLowText),
      Priority.none   => (AppColors.borderSubtle, AppColors.muted),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: textColor, width: 1.5),
      ),
      child: Text(
        priority.label,
        style: AppText.label.copyWith(
          fontSize: 12,
          color: textColor,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _CheckBox extends StatelessWidget {
  const _CheckBox({
    required this.done,
    required this.color,
    required this.borderColor,
    required this.onTap,
    required this.label,
  });

  final bool done;
  final Color color;
  final Color borderColor;
  final VoidCallback onTap;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: SizedBox(
          width: 44,
          height: 44,
          child: Center(
            child: TweenAnimationBuilder<double>(
              key: ValueKey(done),
              tween: Tween(begin: done ? 0.72 : 1.0, end: 1.0),
              duration: const Duration(milliseconds: 260),
              curve: Curves.easeOutBack,
              builder: (context, scale, child) =>
                  Transform.scale(scale: scale, child: child),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: done ? color : Colors.transparent,
                  // Square with rounded corners (8px) per design spec
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: done ? color : borderColor,
                    width: 2,
                  ),
                ),
                child: done
                    ? const Icon(
                        Icons.check_rounded,
                        size: 18,
                        color: Colors.white,
                      )
                    : null,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
