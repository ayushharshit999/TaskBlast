import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:to_do_list/data/task_store.dart';
import 'package:to_do_list/models/task_models.dart';
import 'package:to_do_list/screens/manage_categories_screen.dart';
import 'package:to_do_list/screens/profile_screen.dart';
import 'package:to_do_list/screens/shop_screen.dart';
import 'package:to_do_list/services/celebration_sound.dart';
import 'package:to_do_list/services/discipline_notifications.dart';
import 'package:to_do_list/theme/app_colors.dart';
import 'package:to_do_list/widgets/add_task_sheet.dart';
import 'package:to_do_list/widgets/coin_pill.dart';
import 'package:to_do_list/widgets/completion_celebration.dart';
import 'package:to_do_list/widgets/daily_reward_dialog.dart';
import 'package:to_do_list/widgets/task_tile.dart';
import 'package:to_do_list/widgets/welcome_back_dialog.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.store});

  final TaskStore store;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> with WidgetsBindingObserver {
  static const _celebrationMessages = [
    'Boom! Mission crushed! 💥',
    'Awesome job, Captain! 🚀',
    'Mission accomplished! 🌟',
    'Nailed it! Way to go! ⚡',
    'Streak power! Keep going! 🔥',
  ];

  int _tab = 0;
  bool _menuOpen = false;
  String? _filterId;
  int _celebrationIndex = 0;
  OverlayEntry? _celebrationEntry;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _runLaunchDialogs();
    });
  }

  Future<void> _runLaunchDialogs() async {
    if (!mounted) return;
    DisciplineNotifications.sync(widget.store, requestPermission: true);
    DisciplineNotifications.syncTaskReminders(widget.store);
    if (widget.store.pendingWelcomeBack != WelcomeBackKind.none) {
      await showWelcomeBackDialog(context, widget.store);
    }
    if (mounted && widget.store.canClaimDailyReward) {
      await showDailyRewardDialog(context, widget.store);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed ||
        state == AppLifecycleState.paused) {
      DisciplineNotifications.sync(widget.store);
      DisciplineNotifications.syncTaskReminders(widget.store);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _removeCelebration();
    super.dispose();
  }

  void _removeCelebration() {
    _celebrationEntry?.remove();
    _celebrationEntry = null;
  }

  void _setTab(int tab) {
    setState(() {
      _tab = tab;
      _menuOpen = false;
    });
  }

  Future<void> _openAddTask() async {
    setState(() => _menuOpen = false);
    await showAddTaskSheet(context, widget.store);
  }

  Future<void> _openManageCategories() async {
    setState(() => _menuOpen = false);
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ManageCategoriesScreen(store: widget.store),
      ),
    );
  }

  void _toggleTask(String id) {
    final taskIndex = widget.store.tasks.indexWhere((t) => t.id == id);
    final completing =
        taskIndex != -1 && !widget.store.tasks[taskIndex].done;

    if (completing) {
      HapticFeedback.mediumImpact();
      CelebrationSound.play(widget.store.activeCelebrationId);
    } else {
      HapticFeedback.lightImpact();
    }

    final earnedCoins = widget.store.toggleTask(id);
    DisciplineNotifications.sync(widget.store);
    DisciplineNotifications.syncTaskReminders(widget.store);

    if (completing && mounted) {
      final progress = widget.store.todayProgress;
      final allTodayDone = progress.total > 0 && progress.done == progress.total;
      final message = allTodayDone
          ? "All today's missions complete! 🏆"
          : _celebrationMessages[
              _celebrationIndex++ % _celebrationMessages.length];
      _showCelebration(message, coins: earnedCoins);
    }
  }

  void _showCelebration(String message, {required int coins}) {
    _removeCelebration();
    late final OverlayEntry entry;
    entry = createCompletionCelebrationEntry(
      message: message,
      xp: 10,
      coins: coins,
      celebrationId: widget.store.activeCelebrationId,
      onFinished: () {
        if (_celebrationEntry == entry) {
          _removeCelebration();
        }
      },
    );
    _celebrationEntry = entry;
    Overlay.of(context).insert(entry);
  }

  void _deleteTask(Task task) {
    final removed = widget.store.deleteTask(task.id);
    if (removed == null || !mounted) return;
    DisciplineNotifications.syncTaskReminders(widget.store);
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: const Text('Poof! Mission removed ✨'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () {
              widget.store.restoreTask(removed);
              DisciplineNotifications.syncTaskReminders(widget.store);
            },
          ),
        ),
      );
  }

  Future<void> _showTaskOptions(Task task) async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        side: BorderSide(color: AppColors.ink, width: 2),
      ),
      builder: (ctx) => _TaskOptionsSheet(
        task: task,
        onEdit: () async {
          Navigator.of(ctx).pop();
          await showEditTaskSheet(context, widget.store, task);
        },
        onDelete: () {
          Navigator.of(ctx).pop();
          _deleteTask(task);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        final effectiveFilterId =
            _filterId != null &&
                widget.store.categories.any((c) => c.id == _filterId)
            ? _filterId
            : null;
        final palette = AppThemePalette.of(context);
        return Scaffold(
          backgroundColor: palette.canvas,
          body: Stack(
            children: [
              SafeArea(
                bottom: false,
                child: _tab == 0
                    ? _HomeBody(
                        store: widget.store,
                        filterId: effectiveFilterId,
                        onFilter: (id) => setState(() => _filterId = id),
                        onAvatar: () => _setTab(1),
                        onToggle: _toggleTask,
                        onDelete: _deleteTask,
                        onTaskTap: _showTaskOptions,
                      )
                    : ProfileScreen(store: widget.store),
              ),
              // Scrim overlay when FAB menu is open
              if (_menuOpen)
                Positioned.fill(
                  child: GestureDetector(
                    onTap: () => setState(() => _menuOpen = false),
                    child: const ColoredBox(color: AppColors.scrim),
                  ),
                ),
              // FAB speed-dial menu
              if (_tab == 0 && _menuOpen)
                Positioned(
                  right: 24,
                  bottom: 216,
                  child: _FabMenu(
                    onAddTask: _openAddTask,
                    onManageCategories: _openManageCategories,
                  ),
                ),
              // FAB button
              if (_tab == 0)
                Positioned(
                  right: 24,
                  bottom: 140,
                  child: _Fab(
                    open: _menuOpen,
                    onTap: () => setState(() => _menuOpen = !_menuOpen),
                  ),
                ),
              // Bottom nav bar
              Align(
                alignment: Alignment.bottomCenter,
                child: _BottomBar(index: _tab, onChanged: _setTab),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ── Home body ──────────────────────────────────────────────────────────────

class _HomeBody extends StatelessWidget {
  const _HomeBody({
    required this.store,
    required this.filterId,
    required this.onFilter,
    required this.onAvatar,
    required this.onToggle,
    required this.onDelete,
    required this.onTaskTap,
  });

  final TaskStore store;
  final String? filterId;
  final ValueChanged<String?> onFilter;
  final VoidCallback onAvatar;
  final ValueChanged<String> onToggle;
  final ValueChanged<Task> onDelete;
  final ValueChanged<Task> onTaskTap;

  @override
  Widget build(BuildContext context) {
    final palette = AppThemePalette.of(context);
    final progress = store.todayProgress;
    final emptyAll = store.tasks.isEmpty;
    final visible = store.tasksFor(filterId);
    final percent = percentOf(progress.done, progress.total);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 160),
      children: [
        // ── Header ───────────────────────────────────────────────────
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'TaskBlast 🚀',
                    style: AppText.logo.copyWith(color: palette.ink),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Hey ${store.name}! 🎯',
                    style: AppText.greeting.copyWith(color: palette.muted),
                  ),
                ],
              ),
            ),
            CoinPill(
              coins: store.coins,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => ShopScreen(store: store),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Semantics(
              button: true,
              label: 'Open profile',
              child: GestureDetector(
                onTap: onAvatar,
                child: AvatarBadge(
                  size: 48,
                  emoji: store.avatar,
                  frameId: store.activeFrameId,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),

        // ── Progress banner ──────────────────────────────────────────
        _ProgressBanner(
          empty: emptyAll,
          done: progress.done,
          total: progress.total,
          percent: percent,
        ),
        const SizedBox(height: 20),

        // ── Category filter chips ────────────────────────────────────
        SizedBox(
          height: 46,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            itemCount: store.categories.length + 1,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              if (index == 0) {
                return _FilterChip(
                  key: const Key('chip-all'),
                  label: '🌟 All',
                  selected: filterId == null,
                  onTap: () => onFilter(null),
                );
              }
              final category = store.categories[index - 1];
              return _FilterChip(
                key: Key('chip-${category.id}'),
                label: category.chipLabel,
                selected: filterId == category.id,
                color: category.color,
                onTap: () => onFilter(category.id),
              );
            },
          ),
        ),
        const SizedBox(height: 20),

        // ── Mission list header ──────────────────────────────────────
        if (!emptyAll) ...[
          _MissionHeader(remaining: visible.where((t) => !t.done).length),
          const SizedBox(height: 12),
        ],

        // ── Task list ────────────────────────────────────────────────
        if (emptyAll)
          const _EmptyState()
        else if (visible.isEmpty)
          const _EmptyState(
            title: 'No missions here! 🗂️',
            message: 'Try another category, or add one with +.',
          )
        else
          for (final task in visible) ...[
            Dismissible(
              key: ValueKey(task.id),
              direction: DismissDirection.endToStart,
              background: Container(
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.only(right: 20),
                decoration: BoxDecoration(
                  color: AppColors.danger,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.ink, width: 2),
                ),
                child: const Icon(
                  Icons.delete_outline_rounded,
                  color: Colors.white,
                ),
              ),
              onDismissed: (_) => onDelete(task),
              child: TaskTile(
                task: task,
                category: store.categoryById(task.categoryId),
                onToggle: () => onToggle(task.id),
                onTap: () => onTaskTap(task),
              ),
            ),
            const SizedBox(height: 12),
          ],
      ],
    );
  }
}

// ── Task options bottom sheet ──────────────────────────────────────────────

class _TaskOptionsSheet extends StatelessWidget {
  const _TaskOptionsSheet({
    required this.task,
    required this.onEdit,
    required this.onDelete,
  });

  final Task task;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag handle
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
          // Task title
          Text(
            task.title,
            style: AppText.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 20),
          // Edit button
          _OptionButton(
            icon: Icons.edit_rounded,
            label: 'Edit Mission ✏️',
            color: AppColors.primary,
            onTap: onEdit,
          ),
          const SizedBox(height: 12),
          // Delete button
          _OptionButton(
            icon: Icons.delete_outline_rounded,
            label: 'Delete Mission 🗑️',
            color: AppColors.danger,
            onTap: onDelete,
          ),
        ],
      ),
      ),
    );
  }
}

class _OptionButton extends StatelessWidget {
  const _OptionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 54,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color, width: 2),
          boxShadow: [
            BoxShadow(color: color.withAlpha(80), offset: const Offset(0, 4), blurRadius: 0),
          ],
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 12),
            Text(
              label,
              style: TextStyle(
                fontFamily: AppText.family,
                fontWeight: FontWeight.w800,
                fontSize: 15,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Mission section header ─────────────────────────────────────────────────

class _MissionHeader extends StatelessWidget {
  const _MissionHeader({required this.remaining});

  final int remaining;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Text("Today's Missions 🎯", style: AppText.title),
        const SizedBox(width: 8),
        if (remaining > 0)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
            decoration: BoxDecoration(
              color: AppColors.primarySubtle,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.primary, width: 1.5),
            ),
            child: Text(
              '$remaining left',
              style: AppText.label.copyWith(
                fontSize: 12,
                color: AppColors.primary,
              ),
            ),
          ),
      ],
    );
  }
}

// ── Progress banner ────────────────────────────────────────────────────────

class _ProgressBanner extends StatelessWidget {
  const _ProgressBanner({
    required this.empty,
    required this.done,
    required this.total,
    required this.percent,
  });

  final bool empty;
  final int done;
  final int total;
  final int percent;

  @override
  Widget build(BuildContext context) {
    final fraction = total == 0 ? 0.0 : done / total;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.ink, width: 2),
        boxShadow: const [
          BoxShadow(color: AppColors.ink, offset: Offset(0, 4), blurRadius: 0),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  empty ? 'Ready to blast off? 🚀' : 'Super Progress! 🌟',
                  style: AppText.title.copyWith(fontSize: 18),
                ),
                const SizedBox(height: 4),
                Text(
                  empty
                      ? 'Add your first mission!'
                      : total == 0
                      ? 'No missions due today 📅'
                      : '$done of $total missions done today · $percent%',
                  style: AppText.greeting,
                ),
                const SizedBox(height: 10),
                // Progress bar with ink border
                Container(
                  height: 16,
                  clipBehavior: Clip.hardEdge,
                  decoration: BoxDecoration(
                    color: AppColors.track,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.ink, width: 1.5),
                  ),
                  child: FractionallySizedBox(
                    widthFactor: 1,
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        return Stack(
                          children: [
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 400),
                              curve: Curves.easeOut,
                              width: constraints.maxWidth * fraction,
                              decoration: const BoxDecoration(
                                color: AppColors.accent,
                                borderRadius: BorderRadius.only(
                                  topRight: Radius.circular(20),
                                  bottomRight: Radius.circular(20),
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          // Circular percent indicator
          SizedBox(
            width: 64,
            height: 64,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CircularProgressIndicator(
                  value: fraction,
                  strokeWidth: 6,
                  backgroundColor: AppColors.track,
                  color: AppColors.accent,
                  strokeCap: StrokeCap.round,
                ),
                Text('$percent%', style: AppText.body.copyWith(fontSize: 15)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Empty state ────────────────────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    this.title = 'All clear, Captain! 🌟',
    this.message =
        "You've crushed all your missions, or haven't added any yet.\nTap + to launch a new mission!",
  });

  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 36),
      child: Column(
        children: [
          const Text('🗺️', style: TextStyle(fontSize: 56)),
          const SizedBox(height: 12),
          Text(title, style: AppText.title, textAlign: TextAlign.center),
          const SizedBox(height: 8),
          Text(message, textAlign: TextAlign.center, style: AppText.greeting),
        ],
      ),
    );
  }
}

// ── Filter chip ────────────────────────────────────────────────────────────

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.color,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final activeColor = color ?? AppColors.primary;
    final bgColor = selected ? activeColor : AppColors.surface;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        height: 36,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(9999),
          border: Border.all(
            color: selected ? activeColor : AppColors.ink,
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.ink,
              offset: const Offset(0, 3),
              blurRadius: 0,
            ),
          ],
        ),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: AppText.family,
            fontWeight: FontWeight.w800,
            fontSize: 13,
            color: selected ? Colors.white : AppColors.ink,
          ),
        ),
      ),
    );
  }
}

// ── FAB ───────────────────────────────────────────────────────────────────

class _Fab extends StatelessWidget {
  const _Fab({required this.open, required this.onTap});

  final bool open;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: open ? 'Close menu' : 'Add mission',
      child: GestureDetector(
        key: const Key('fab'),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: open ? AppColors.ink : AppColors.primary,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.ink, width: 2),
            boxShadow: const [
              BoxShadow(
                color: AppColors.ink,
                offset: Offset(0, 6),
                blurRadius: 0,
              ),
            ],
          ),
          alignment: Alignment.center,
          child: AnimatedRotation(
            turns: open ? 0.125 : 0, // 45° rotation when open → ✕
            duration: const Duration(milliseconds: 200),
            child: Icon(
              open ? Icons.close_rounded : Icons.add_rounded,
              color: Colors.white,
              size: 28,
            ),
          ),
        ),
      ),
    );
  }
}

// ── FAB speed-dial menu ────────────────────────────────────────────────────

class _FabMenu extends StatelessWidget {
  const _FabMenu({required this.onAddTask, required this.onManageCategories});

  final VoidCallback onAddTask;
  final VoidCallback onManageCategories;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 220,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.ink, width: 2),
        boxShadow: const [
          BoxShadow(color: AppColors.ink, offset: Offset(0, 4), blurRadius: 0),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _MenuRow(label: '📝  New Mission', onTap: onAddTask),
          Divider(height: 1, color: AppColors.borderSubtle),
          _MenuRow(label: '🏷️  Categories', onTap: onManageCategories),
        ],
      ),
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: SizedBox(
        height: 48,
        child: Align(
          alignment: Alignment.centerLeft,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(label, style: AppText.body),
          ),
        ),
      ),
    );
  }
}

// ── Bottom navigation bar ──────────────────────────────────────────────────

class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.index, required this.onChanged});

  final int index;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.ink, width: 2)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64,
          child: Row(
            children: [
              _TabButton(
                label: 'Tasks',
                icon: Icons.checklist_rounded,
                selected: index == 0,
                onTap: () => onChanged(0),
              ),
              _TabButton(
                label: 'Stats & Profile',
                icon: Icons.insights_rounded,
                selected: index == 1,
                onTap: () => onChanged(1),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  const _TabButton({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.primary : AppColors.muted;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontFamily: AppText.family,
                fontWeight: FontWeight.w800,
                fontSize: 11,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
