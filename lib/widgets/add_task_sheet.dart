import 'package:flutter/material.dart';
import 'package:to_do_list/data/task_store.dart';
import 'package:to_do_list/models/task_models.dart';
import 'package:to_do_list/services/discipline_notifications.dart';
import 'package:to_do_list/theme/app_colors.dart';

Future<void> showAddTaskSheet(BuildContext context, TaskStore store) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      side: BorderSide(color: AppColors.ink, width: 2),
    ),
    builder: (context) => AddTaskSheet(store: store),
  );
}

Future<void> showEditTaskSheet(BuildContext context, TaskStore store, Task task) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      side: BorderSide(color: AppColors.ink, width: 2),
    ),
    builder: (context) => AddTaskSheet(store: store, editTask: task),
  );
}

class AddTaskSheet extends StatefulWidget {
  const AddTaskSheet({super.key, required this.store, this.editTask});

  final TaskStore store;
  final Task? editTask;

  @override
  State<AddTaskSheet> createState() => _AddTaskSheetState();
}

class _AddTaskSheetState extends State<AddTaskSheet> {
  late final _title = TextEditingController(
    text: widget.editTask?.title ?? '',
  );
  late String _categoryId =
      widget.editTask != null &&
          widget.store.categories.any((c) => c.id == widget.editTask!.categoryId)
      ? widget.editTask!.categoryId
      : widget.store.categories.first.id;
  late DateTime _due = widget.editTask?.due ?? dateOnly(DateTime.now());
  late Priority _priority = widget.editTask?.priority ?? Priority.medium;
  late bool _reminder = widget.editTask?.reminder ?? true;
  late TimeOfDay _reminderTime = _initialReminderTime();
  bool _showError = false;

  bool get _isEditing => widget.editTask != null;

  TimeOfDay _initialReminderTime() {
    final edit = widget.editTask;
    if (edit?.reminderHour != null && edit?.reminderMinute != null) {
      return TimeOfDay(
        hour: edit!.reminderHour!,
        minute: edit.reminderMinute!,
      );
    }
    final nextHour = DateTime.now().add(const Duration(hours: 1));
    return TimeOfDay(hour: nextHour.hour, minute: (nextHour.minute ~/ 5) * 5);
  }

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  bool get _titleOk => _title.text.trim().isNotEmpty;

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _due,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
    );
    if (picked != null) setState(() => _due = dateOnly(picked));
  }

  Future<void> _pickReminderTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _reminderTime,
    );
    if (picked != null) setState(() => _reminderTime = picked);
  }

  void _submit() {
    if (!_titleOk) {
      setState(() => _showError = true);
      return;
    }
    final hour = _reminder ? _reminderTime.hour : null;
    final minute = _reminder ? _reminderTime.minute : null;
    if (_isEditing) {
      widget.store.updateTask(
        id: widget.editTask!.id,
        title: _title.text,
        categoryId: _categoryId,
        due: _due,
        priority: _priority,
        reminder: _reminder,
        reminderHour: hour,
        reminderMinute: minute,
      );
    } else {
      widget.store.addTask(
        title: _title.text,
        categoryId: _categoryId,
        due: _due,
        priority: _priority,
        reminder: _reminder,
        reminderHour: hour,
        reminderMinute: minute,
      );
    }
    DisciplineNotifications.syncTaskReminders(
      widget.store,
      requestPermission: _reminder,
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    final navBottom = MediaQuery.viewPaddingOf(context).bottom;
    final today = isSameDay(_due, DateTime.now());
    return Padding(
      padding: EdgeInsets.only(bottom: bottom == 0 ? navBottom : bottom),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.92,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Drag handle ─────────────────────────────────────────
              Center(
                child: Container(
                  width: 48,
                  height: 5,
                  decoration: BoxDecoration(
                    color: AppColors.borderSubtle,
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // ── Header ──────────────────────────────────────────────
              Row(
                children: [
                  Expanded(
                    child: Text(
                      _isEditing ? 'Edit Mission ✏️' : 'New Mission! 🚀',
                      style: AppText.title,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    tooltip: 'Close',
                    icon: const Icon(Icons.close_rounded),
                    color: AppColors.ink,
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // ── Title field ──────────────────────────────────────────
              const Text("WHAT'S THE MISSION? ✏️", style: AppText.section),
              const SizedBox(height: 8),
              TextField(
                key: const Key('task-title'),
                controller: _title,
                textInputAction: TextInputAction.done,
                onChanged: (_) {
                  if (_showError) setState(() => _showError = !_titleOk);
                },
                style: AppText.body,
                decoration: InputDecoration(
                  hintText: 'e.g. Build Lego castle, Math homework...',
                  hintStyle: AppText.body.copyWith(color: AppColors.disabledText),
                  filled: true,
                  fillColor: AppColors.canvas,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 16,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: _showError ? AppColors.danger : AppColors.ink,
                      width: 2,
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: _showError ? AppColors.danger : AppColors.ink,
                      width: 2,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: _showError ? AppColors.danger : AppColors.primary,
                      width: 2,
                    ),
                  ),
                ),
              ),
              if (_showError) ...[
                const SizedBox(height: 6),
                const Text(
                  '⚠️ Mission needs a name before blastoff!',
                  style: TextStyle(
                    fontFamily: AppText.family,
                    color: AppColors.danger,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ],
              const SizedBox(height: 18),

              // ── Category ─────────────────────────────────────────────
              const Text('CATEGORY 🏷️', style: AppText.section),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final category in widget.store.categories)
                    _ChoiceChip(
                      label: category.chipLabel,
                      selected: category.id == _categoryId,
                      color: category.color,
                      onTap: () => setState(() => _categoryId = category.id),
                    ),
                ],
              ),
              const SizedBox(height: 18),

              // ── Due date ─────────────────────────────────────────────
              const Text('WHEN IS IT DUE? ⏰', style: AppText.section),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _ChoiceChip(
                      label: '📅 Today',
                      selected: today,
                      expand: true,
                      onTap: () => setState(() => _due = dateOnly(DateTime.now())),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _ChoiceChip(
                      label: today ? '🕒 Set Date' : '📆 ${prettyDate(_due)}',
                      selected: !today,
                      expand: true,
                      onTap: _pickDate,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // ── Priority ─────────────────────────────────────────────
              const Text('PRIORITY LEVEL ⚡', style: AppText.section),
              const SizedBox(height: 8),
              Row(
                children: [
                  for (final entry in const [
                    (Priority.low,    '🌱 Chill'),
                    (Priority.medium, '⚡ Normal'),
                    (Priority.high,   '🔥 Urgent!'),
                  ]) ...[
                    Expanded(
                      child: _PriorityChip(
                        label: entry.$2,
                        priority: entry.$1,
                        selected: _priority == entry.$1,
                        onTap: () => setState(() => _priority = entry.$1),
                      ),
                    ),
                    if (entry.$1 != Priority.high) const SizedBox(width: 8),
                  ],
                ],
              ),
              const SizedBox(height: 18),

              // ── Reminder toggle ───────────────────────────────────────
              Row(
                children: [
                  const Icon(
                    Icons.alarm_rounded,
                    size: 20,
                    color: AppColors.ink,
                  ),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text('SEND ME A REMINDER', style: AppText.section),
                  ),
                  _Toggle(
                    value: _reminder,
                    onChanged: (value) => setState(() => _reminder = value),
                  ),
                ],
              ),
              if (_reminder) ...[
                const SizedBox(height: 10),
                GestureDetector(
                  onTap: _pickReminderTime,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.warningSubtle,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.ink, width: 1.5),
                    ),
                    child: Row(
                      children: [
                        const Text('⏰', style: TextStyle(fontSize: 16)),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Remind at ${_reminderTime.format(context)}',
                            style: AppText.label.copyWith(fontSize: 13),
                          ),
                        ),
                        Text(
                          'Change',
                          style: AppText.label.copyWith(
                            fontSize: 12,
                            color: AppColors.primaryHover,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 20),

              // ── CTA ───────────────────────────────────────────────────
              PrimaryButton(
                label: _isEditing
                    ? 'Save Changes ✅'
                    : 'Blast Off! Add Mission 🚀',
                enabledLook: _titleOk,
                onPressed: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Shared primary button ──────────────────────────────────────────────────

class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.enabledLook = true,
  });

  final String label;
  final VoidCallback onPressed;
  final bool enabledLook;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        height: 56,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: enabledLook ? AppColors.primary : AppColors.disabled,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppColors.ink,
            width: 2,
          ),
          boxShadow: enabledLook
              ? const [
                  BoxShadow(
                    color: AppColors.ink,
                    offset: Offset(0, 6),
                    blurRadius: 0,
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: AppText.button.copyWith(
            color: enabledLook ? Colors.white : AppColors.disabledText,
          ),
        ),
      ),
    );
  }
}

// ── Category/date/priority choice chips ───────────────────────────────────

class _ChoiceChip extends StatelessWidget {
  const _ChoiceChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.color,
    this.expand = false,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color? color;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final activeColor = color ?? AppColors.ink;
    final fill = selected ? activeColor : AppColors.surface;
    final textColor = selected ? Colors.white : AppColors.ink;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        height: expand ? 44 : 36,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? activeColor : AppColors.ink,
            width: 2,
          ),
          boxShadow: const [
            BoxShadow(
              color: AppColors.ink,
              offset: Offset(0, 3),
              blurRadius: 0,
            ),
          ],
        ),
        child: Row(
          mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: AppText.family,
                  fontSize: expand ? 14 : 13,
                  fontWeight: FontWeight.w800,
                  color: textColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Priority chip (colored per priority level) ────────────────────────────

class _PriorityChip extends StatelessWidget {
  const _PriorityChip({
    required this.label,
    required this.priority,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final Priority priority;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (activeBg, activeText) = switch (priority) {
      Priority.high   => (AppColors.priorityHighBg, AppColors.priorityHighText),
      Priority.medium => (AppColors.priorityMedBg, AppColors.priorityMedText),
      Priority.low    => (AppColors.priorityLowBg, AppColors.priorityLowText),
      Priority.none   => (AppColors.borderSubtle, AppColors.muted),
    };

    final fill = selected ? activeBg : AppColors.surface;
    final border = selected ? activeText : AppColors.ink;
    final textColor = selected ? activeText : AppColors.muted;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        height: 44,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: border, width: 2),
          boxShadow: const [
            BoxShadow(
              color: AppColors.ink,
              offset: Offset(0, 3),
              blurRadius: 0,
            ),
          ],
        ),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: AppText.family,
            fontSize: 13,
            fontWeight: FontWeight.w800,
            color: textColor,
          ),
        ),
      ),
    );
  }
}

// ── Toggle switch ──────────────────────────────────────────────────────────

class _Toggle extends StatelessWidget {
  const _Toggle({required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      toggled: value,
      label: 'Send me a reminder',
      child: GestureDetector(
        onTap: () => onChanged(!value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          width: 52,
          height: 28,
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: value ? AppColors.primary : AppColors.borderSubtle,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.ink, width: 1.5),
          ),
          child: AnimatedAlign(
            duration: const Duration(milliseconds: 160),
            alignment: value ? Alignment.centerRight : Alignment.centerLeft,
            child: Container(
              width: 20,
              height: 20,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
