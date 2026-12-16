import 'package:flutter/material.dart';
import 'package:to_do_list/data/task_store.dart';
import 'package:to_do_list/models/task_models.dart';
import 'package:to_do_list/theme/app_colors.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, required this.store});

  final TaskStore store;

  @override
  Widget build(BuildContext context) {
    final week = store.weekCounts();
    final maxCount = week.fold<int>(
      1,
      (max, day) => day.count > max ? day.count : max,
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
      children: [
        // ── Screen title ─────────────────────────────────────────────
        const Text('My Quest Stats 🏆', style: AppText.logo),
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

  Future<void> _editName(BuildContext context) async {
    final controller = TextEditingController(text: store.name);
    final next = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.ink, width: 2),
        ),
        title: const Text('What should we call you?', style: AppText.title),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(hintText: 'Your name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (next != null) store.setName(next);
  }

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
    final xpFraction = store.xpToNextLevel == 0
        ? 0.0
        : store.xpInLevel / store.xpToNextLevel;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 20),
      decoration: _cardDecoration(),
      child: Column(
        children: [
          GestureDetector(
            onTap: onEditAvatar,
            child: AvatarBadge(size: 80, emojiSize: 40, emoji: store.avatar),
          ),
          const SizedBox(height: 10),
          GestureDetector(
            onTap: onEditName,
            child: Text(
              '${store.name} the Great 🌟',
              textAlign: TextAlign.center,
              style: AppText.title,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'Lvl ${store.level} · ${rankFor(store.level)}',
            style: AppText.greeting,
          ),
          const SizedBox(height: 10),
          // Streak pill
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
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
  });

  final double size;
  final double emojiSize;
  final String emoji;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: [Color(0xFFFFB088), AppColors.primary],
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
      (emoji: '🔥', value: '${store.streak}', label: 'Best Streak'),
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

class _BadgeGrid extends StatelessWidget {
  const _BadgeGrid({required this.store});

  final TaskStore store;

  @override
  Widget build(BuildContext context) {
    final badges = [
      (
        emoji: '🌅',
        title: 'Early Bird',
        detail: 'Done before 8 AM',
        unlocked: store.earlyBird,
      ),
      (
        emoji: '🏆',
        title: 'Task Master',
        detail: '100 Missions Done',
        unlocked: store.lifetimeCompleted >= 100,
      ),
      (
        emoji: '🔥',
        title: '7-Day Streak',
        detail: 'No days missed',
        unlocked: store.streak >= 7,
      ),
      (
        emoji: '📚',
        title: 'Bookworm',
        detail: '10 Study Tasks',
        unlocked: store.studyCompleted >= 10,
      ),
      (
        emoji: '🧹',
        title: 'Neat Freak',
        detail: '5 Chore Tasks',
        unlocked: store.choresCompleted >= 5,
      ),
      (
        emoji: '🚀',
        title: 'Blast Master',
        detail: 'Level 5 reached',
        unlocked: store.level >= 5,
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
          Opacity(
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
