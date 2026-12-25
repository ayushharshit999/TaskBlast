import 'package:flutter/material.dart';
import 'package:to_do_list/data/task_store.dart';
import 'package:to_do_list/models/shop_models.dart';
import 'package:to_do_list/models/task_models.dart';
import 'package:to_do_list/screens/shop_screen.dart';
import 'package:to_do_list/services/discipline_notifications.dart';
import 'package:to_do_list/theme/app_colors.dart';
import 'package:to_do_list/widgets/coin_pill.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, required this.store});

  final TaskStore store;

  @override
  Widget build(BuildContext context) {
    final palette = AppThemePalette.of(context);
    final week = store.weekCounts();
    final maxCount = week.fold<int>(
      1,
      (max, day) => day.count > max ? day.count : max,
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
      children: [
        // ── Screen title ─────────────────────────────────────────────
        Row(
          children: [
            Expanded(
              child: Text(
                'My Quest Stats 🏆',
                style: AppText.logo.copyWith(color: palette.ink),
              ),
            ),
            Semantics(
              button: true,
              label: 'Open Quest Shop',
              child: GestureDetector(
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => ShopScreen(store: store),
                  ),
                ),
                child: Container(
                  width: 44,
                  height: 44,
                  alignment: Alignment.center,
                  decoration: hardShadowCard(
                    color: AppColors.warningSubtle,
                    radius: 14,
                    shadowOffset: 3,
                  ),
                  child: const Text('🛒', style: TextStyle(fontSize: 22)),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // ── Profile hero card ─────────────────────────────────────────
        _ProfileHero(
          store: store,
          onEditName: () => _editName(context),
          onEditAvatar: () => _editAvatar(context),
        ),
        const SizedBox(height: 16),

        // ── 2×2 Stats grid ────────────────────────────────────────────
        _StatsGrid(store: store),
        const SizedBox(height: 16),

        // ── Weekly triumphs chart ─────────────────────────────────────
        _WeeklyChart(week: week, maxCount: maxCount),
        const SizedBox(height: 16),

        // ── Badges ───────────────────────────────────────────────────
        const Text('Badges Unlocked 🏅', style: AppText.title),
        const SizedBox(height: 12),
        _BadgeGrid(store: store),
        const SizedBox(height: 16),

        // ── Discipline Reminders toggle ───────────────────────────────
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: _cardDecoration(
            color: palette.surface,
            borderColor: palette.ink,
          ),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.warningSubtle,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: palette.ink, width: 1.5),
                ),
                child: const Text('🔔', style: TextStyle(fontSize: 20)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Discipline Reminders',
                      style: AppText.body.copyWith(
                        fontSize: 15,
                        color: palette.ink,
                      ),
                    ),
                    Text(
                      'Nudge every 3h when inactive (8 AM–10 PM)',
                      style: AppText.greeting.copyWith(
                        fontSize: 12,
                        color: palette.muted,
                      ),
                    ),
                  ],
                ),
              ),
              Switch.adaptive(
                value: store.disciplineRemindersEnabled,
                activeTrackColor: palette.accent,
                onChanged: (value) {
                  store.setDisciplineReminders(value);
                  DisciplineNotifications.sync(
                    store,
                    requestPermission: value,
                  );
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // ── Motivational quote ────────────────────────────────────────
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.accentSubtle,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.accent, width: 1.5),
          ),
          child: Text(
            '💡  "You are doing awesome, ${store.name}! Every small mission gets you closer to your goal!"',
            style: AppText.greeting.copyWith(
              color: AppColors.ink,
              height: 1.4,
              fontStyle: FontStyle.italic,
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _editName(BuildContext context) =>
      showEditNameDialog(context, store);

  Future<void> _editAvatar(BuildContext context) async {
    const avatars = ['😄', '🦊', '🚀', '🦄', '🐱', '⚡', '🐼', '🌟'];
    final picked = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.ink, width: 2),
        ),
        title: const Text('Pick Hero Avatar ✨', style: AppText.title),
        content: Wrap(
          spacing: 10,
          runSpacing: 10,
          alignment: WrapAlignment.center,
          children: [
            for (final emoji in avatars)
              GestureDetector(
                onTap: () => Navigator.pop(context, emoji),
                child: Container(
                  width: 52,
                  height: 52,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: store.avatar == emoji
                        ? AppColors.primarySubtle
                        : AppColors.canvas,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: store.avatar == emoji
                          ? AppColors.primary
                          : AppColors.ink,
                      width: 2,
                    ),
                  ),
                  child: Text(emoji, style: const TextStyle(fontSize: 26)),
                ),
              ),
          ],
        ),
      ),
    );
    if (picked != null) store.setAvatar(picked);
  }
}

// ── Profile hero card ──────────────────────────────────────────────────────

class _ProfileHero extends StatelessWidget {
  const _ProfileHero({
    required this.store,
    required this.onEditName,
    required this.onEditAvatar,
  });

  final TaskStore store;
  final VoidCallback onEditName;
  final VoidCallback onEditAvatar;

  @override
  Widget build(BuildContext context) {
    final palette = AppThemePalette.of(context);
    final xpFraction = store.xpToNextLevel == 0
        ? 0.0
        : store.xpInLevel / store.xpToNextLevel;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 20),
      decoration: _cardDecoration(
        color: palette.surface,
        borderColor: palette.ink,
      ),
      child: Column(
        children: [
          GestureDetector(
            onTap: onEditAvatar,
            child: AvatarBadge(
              size: 80,
              emojiSize: 40,
              emoji: store.avatar,
              frameId: store.activeFrameId,
            ),
          ),
          const SizedBox(height: 10),
          GestureDetector(
            onTap: onEditName,
            child: Text(
              '${store.name} the Great 🌟',
              textAlign: TextAlign.center,
              style: AppText.title.copyWith(color: palette.ink),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'Lvl ${store.level} · ${rankFor(store.level)}',
            style: AppText.greeting.copyWith(color: palette.muted),
          ),
          const SizedBox(height: 10),
          // Streak & coin pills
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.dangerSubtle,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.danger, width: 1.5),
                ),
                child: Text(
                  '🔥 ${store.streak} DAY STREAK!',
                  style: AppText.body.copyWith(
                    fontSize: 14,
                    color: AppColors.danger,
                  ),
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
              if (store.streakFreezes > 0)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.creativeBg,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.ink, width: 2),
                  ),
                  child: Text(
                    '🧊 ${store.streakFreezes}',
                    style: AppText.label.copyWith(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: AppColors.ink,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          // XP bar
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'XP to Level ${store.level + 1}',
                    style: AppText.section,
                  ),
                  Text(
                    '${store.xpInLevel} / ${store.xpToNextLevel}',
                    style: AppText.label.copyWith(fontSize: 12),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Container(
                height: 14,
                clipBehavior: Clip.hardEdge,
                decoration: BoxDecoration(
                  color: AppColors.track,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.ink, width: 1.5),
                ),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    return Stack(
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 400),
                          curve: Curves.easeOut,
                          width: constraints.maxWidth * xpFraction,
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
            ],
          ),
        ],
      ),
    );
  }
}

// ── Avatar widget (shared) ─────────────────────────────────────────────────

class AvatarBadge extends StatelessWidget {
  const AvatarBadge({
    super.key,
    required this.size,
    this.emojiSize = 24,
    this.emoji = '😄',
    this.frameId = defaultFrameId,
  });

  final double size;
  final double emojiSize;
  final String emoji;
  final String frameId;

  @override
  Widget build(BuildContext context) {
    final colors = frameColorsFor(frameId);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: colors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      alignment: Alignment.center,
      child: Text(emoji, style: TextStyle(fontSize: emojiSize)),
    );
  }
}

// ── 2×2 Stats grid ────────────────────────────────────────────────────────

class _StatsGrid extends StatelessWidget {
  const _StatsGrid({required this.store});

  final TaskStore store;

  @override
  Widget build(BuildContext context) {
    final stats = [
      (emoji: '✅', value: '${store.lifetimeCompleted}', label: 'Done'),
      (emoji: '⚡', value: '${store.completionRate}%', label: 'On-Time Rate'),
      (emoji: '🔥', value: '${store.bestStreak}', label: 'Best Streak'),
      (emoji: '📚', value: '${store.studyCompleted}', label: 'Study Tasks'),
    ];

    return Column(
      children: [
        Row(
          children: [
            Expanded(child: _StatCard(stat: stats[0])),
            const SizedBox(width: 12),
            Expanded(child: _StatCard(stat: stats[1])),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _StatCard(stat: stats[2])),
            const SizedBox(width: 12),
            Expanded(child: _StatCard(stat: stats[3])),
          ],
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.stat});

  final ({String emoji, String value, String label}) stat;

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.center,
      padding: const EdgeInsets.all(14),
      decoration: _cardDecoration(),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(stat.emoji, style: const TextStyle(fontSize: 24)),
          const SizedBox(height: 4),
          Text(
            stat.value,
            style: AppText.title.copyWith(fontSize: 22, color: AppColors.ink),
          ),
          Text(
            stat.label,
            style: AppText.greeting.copyWith(fontSize: 12),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

// ── Weekly triumphs chart ─────────────────────────────────────────────────

class _WeeklyChart extends StatelessWidget {
  const _WeeklyChart({required this.week, required this.maxCount});

  final List<({DateTime day, String label, int count})> week;
  final int maxCount;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("This Week's Triumphs ⚡", style: AppText.title),
          const SizedBox(height: 12),
          SizedBox(
            height: 140,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (final day in week)
                  Expanded(
                    child: _WeekBar(
                      label: day.label,
                      count: day.count,
                      maxCount: maxCount,
                      today: isSameDay(day.day, DateTime.now()),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _WeekBar extends StatelessWidget {
  const _WeekBar({
    required this.label,
    required this.count,
    required this.maxCount,
    required this.today,
  });

  final String label;
  final int count;
  final int maxCount;
  final bool today;

  @override
  Widget build(BuildContext context) {
    final barHeight = 8.0 + (count / maxCount) * 78;
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Text(
          '$count',
          style: AppText.greeting.copyWith(fontSize: 11, color: AppColors.ink),
        ),
        const SizedBox(height: 4),
        AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          width: 18,
          height: barHeight,
          decoration: BoxDecoration(
            color: today ? AppColors.primary : AppColors.accent,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.ink, width: 1.5),
          ),
        ),
        const SizedBox(height: 6),
        Text(label, style: AppText.greeting.copyWith(fontSize: 11)),
      ],
    );
  }
}

// ── Badges grid ────────────────────────────────────────────────────────────

class _BadgeInfo {
  const _BadgeInfo({
    required this.emoji,
    required this.title,
    required this.detail,
    required this.criteria,
    required this.unlocked,
    this.progressText,
  });

  final String emoji;
  final String title;
  final String detail;
  final String criteria;
  final bool unlocked;
  final String? progressText;
}

class _BadgeGrid extends StatelessWidget {
  const _BadgeGrid({required this.store});

  final TaskStore store;

  @override
  Widget build(BuildContext context) {
    final badges = [
      _BadgeInfo(
        emoji: '🌅',
        title: 'Early Bird',
        detail: 'Done before 8 AM',
        criteria: 'Complete any mission before 8:00 AM.',
        unlocked: store.earlyBird,
      ),
      _BadgeInfo(
        emoji: '🏆',
        title: 'Task Master',
        detail: '100 Missions Done',
        criteria: 'Complete 100 missions in total.',
        unlocked: store.lifetimeCompleted >= 100,
        progressText: '${store.lifetimeCompleted.clamp(0, 100)} / 100 missions',
      ),
      _BadgeInfo(
        emoji: '🔥',
        title: '7-Day Streak',
        detail: 'No days missed',
        criteria: 'Keep a 7-day streak without missing a day.',
        unlocked: store.streak >= 7,
        progressText: '${store.streak.clamp(0, 7)} / 7 days',
      ),
      _BadgeInfo(
        emoji: '📚',
        title: 'Bookworm',
        detail: '10 Study Tasks',
        criteria: 'Complete 10 missions in the Study category.',
        unlocked: store.studyCompleted >= 10,
        progressText: '${store.studyCompleted.clamp(0, 10)} / 10 Study tasks',
      ),
      _BadgeInfo(
        emoji: '🧹',
        title: 'Neat Freak',
        detail: '5 Chore Tasks',
        criteria: 'Complete 5 missions in the Chores category.',
        unlocked: store.choresCompleted >= 5,
        progressText: '${store.choresCompleted.clamp(0, 5)} / 5 Chore tasks',
      ),
      _BadgeInfo(
        emoji: '🚀',
        title: 'Blast Master',
        detail: 'Level 5 reached',
        criteria: 'Reach Level 5 by earning XP from missions.',
        unlocked: store.level >= 5,
        progressText: 'Level ${store.level} / 5',
      ),
    ];

    return GridView.count(
      crossAxisCount: 3,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      childAspectRatio: 0.9,
      children: [
        for (final badge in badges)
          GestureDetector(
            onTap: badge.unlocked
                ? null
                : () => _showLockedBadgeCriteria(context, badge),
            child: Opacity(
              opacity: badge.unlocked ? 1.0 : 0.4,
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: _cardDecoration(
                  color: badge.unlocked
                      ? AppColors.accentSubtle
                      : AppColors.surface,
                  borderColor: badge.unlocked
                      ? AppColors.accent
                      : AppColors.borderSubtle,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: badge.unlocked
                            ? AppColors.surface
                            : AppColors.borderSubtle,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: badge.unlocked
                          ? Text(
                              badge.emoji,
                              style: const TextStyle(fontSize: 24),
                            )
                          : const Icon(
                              Icons.lock_outline_rounded,
                              size: 20,
                              color: AppColors.muted,
                            ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      badge.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: AppText.label.copyWith(fontSize: 12),
                    ),
                    Text(
                      badge.unlocked ? badge.detail : 'Locked',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: AppText.greeting.copyWith(fontSize: 10),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  void _showLockedBadgeCriteria(BuildContext context, _BadgeInfo badge) {
    showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Dismiss badge criteria',
      barrierColor: AppColors.scrim,
      transitionDuration: const Duration(milliseconds: 180),
      pageBuilder: (dialogContext, animation, secondaryAnimation) {
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => Navigator.of(dialogContext).pop(),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: Material(
                type: MaterialType.transparency,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 340),
                  child: Container(
                    padding: const EdgeInsets.all(22),
                    decoration: hardShadowCard(
                      color: AppColors.surface,
                      radius: 24,
                      shadowOffset: 6,
                      borderColor: AppColors.ink,
                      borderWidth: 2,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.warningSubtle,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: AppColors.ink,
                              width: 1.5,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.lock_outline_rounded,
                                size: 14,
                                color: AppColors.ink,
                              ),
                              const SizedBox(width: 5),
                              Text(
                                'LOCKED BADGE',
                                style: AppText.section.copyWith(
                                  fontSize: 11,
                                  color: AppColors.ink,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        Container(
                          width: 68,
                          height: 68,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: AppColors.canvas,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: AppColors.ink,
                              width: 2,
                            ),
                          ),
                          child: Text(
                            badge.emoji,
                            style: const TextStyle(fontSize: 34),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          badge.title,
                          textAlign: TextAlign.center,
                          style: AppText.title,
                        ),
                        const SizedBox(height: 12),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.primarySubtle,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: AppColors.ink,
                              width: 1.5,
                            ),
                          ),
                          child: Column(
                            children: [
                              Text(
                                'HOW TO UNLOCK',
                                style: AppText.section.copyWith(
                                  fontSize: 11,
                                  color: AppColors.primaryHover,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                badge.criteria,
                                textAlign: TextAlign.center,
                                style: AppText.body.copyWith(
                                  fontSize: 15,
                                  height: 1.35,
                                ),
                              ),
                              if (badge.progressText != null) ...[
                                const SizedBox(height: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.surface,
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(
                                      color: AppColors.borderSubtle,
                                      width: 1.5,
                                    ),
                                  ),
                                  child: Text(
                                    'Progress: ${badge.progressText}',
                                    style: AppText.label.copyWith(
                                      fontSize: 12,
                                      color: AppColors.muted,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          'Tap anywhere to close',
                          style: AppText.greeting.copyWith(
                            fontSize: 12,
                            color: AppColors.subtle,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
      transitionBuilder: (context, animation, _, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutBack,
          reverseCurve: Curves.easeIn,
        );
        return FadeTransition(
          opacity: animation,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.9, end: 1.0).animate(curved),
            child: child,
          ),
        );
      },
    );
  }
}

Future<void> showEditNameDialog(BuildContext context, TaskStore store) async {
  final next = await showDialog<String>(
    context: context,
    builder: (context) => _EditNameDialog(initialName: store.name),
  );
  if (next != null) store.setName(next);
}

class _EditNameDialog extends StatefulWidget {
  const _EditNameDialog({required this.initialName});

  final String initialName;

  @override
  State<_EditNameDialog> createState() => _EditNameDialogState();
}

class _EditNameDialogState extends State<_EditNameDialog> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initialName,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppThemePalette.of(context);
    return AlertDialog(
      backgroundColor: palette.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: palette.ink, width: 2),
      ),
      title: Text(
        'What should we call you?',
        style: AppText.title.copyWith(color: palette.ink),
      ),
      content: TextField(
        controller: _controller,
        autofocus: true,
        textCapitalization: TextCapitalization.words,
        style: AppText.body.copyWith(color: palette.ink),
        decoration: const InputDecoration(hintText: 'Your name'),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, _controller.text.trim()),
          child: const Text('Save'),
        ),
      ],
    );
  }
}

// ── Shared card decoration ─────────────────────────────────────────────────

BoxDecoration _cardDecoration({
  Color color = AppColors.surface,
  double radius = 20,
  Color borderColor = AppColors.ink,
}) => BoxDecoration(
  color: color,
  borderRadius: BorderRadius.circular(radius),
  border: Border.all(color: borderColor, width: 2),
  boxShadow: [
    BoxShadow(color: borderColor, offset: const Offset(0, 4), blurRadius: 0),
  ],
);
