import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:to_do_list/data/task_store.dart';
import 'package:to_do_list/services/ad_service.dart';
import 'package:to_do_list/services/celebration_sound.dart';
import 'package:to_do_list/theme/app_colors.dart';

/// Shows the 7-day daily login reward dialog if [store.canClaimDailyReward] is true.
Future<void> showDailyRewardDialog(BuildContext context, TaskStore store) {
  final targetDay = store.nextDailyRewardDay;
  final isDay7 = targetDay == 7;
  final rewardCoins = TaskStore.dailyRewardCoins[targetDay - 1];

  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Dismiss daily reward',
    barrierColor: AppColors.scrim,
    transitionDuration: const Duration(milliseconds: 220),
    pageBuilder: (dialogContext, animation, secondaryAnimation) {
      final palette = AppThemePalette.of(dialogContext);

      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Material(
            type: MaterialType.transparency,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 380),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: hardShadowCard(
                  color: palette.surface,
                  borderColor: palette.ink,
                  radius: 26,
                  shadowOffset: 6,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // ── Top pill ────────────────────────────────────────────
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.warningSubtle,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: AppColors.ink, width: 1.5),
                      ),
                      child: Text(
                        '🎁 DAILY LOGIN REWARD',
                        style: AppText.section.copyWith(
                          fontSize: 11,
                          color: AppColors.ink,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Day $targetDay of 7 ✨',
                      style: AppText.title.copyWith(color: palette.ink),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Log in daily without missing a day!',
                      textAlign: TextAlign.center,
                      style: AppText.greeting.copyWith(
                        fontSize: 13,
                        color: palette.muted,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // ── Days 1–6 grid ───────────────────────────────────────
                    GridView.count(
                      crossAxisCount: 3,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      mainAxisSpacing: 8,
                      crossAxisSpacing: 8,
                      childAspectRatio: 1.0,
                      children: [
                        for (var day = 1; day <= 6; day++)
                          _DayRewardTile(
                            day: day,
                            coins: TaskStore.dailyRewardCoins[day - 1],
                            claimed: day < targetDay,
                            isToday: day == targetDay,
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    // ── Day 7 Grand Prize ───────────────────────────────────
                    _DaySevenCard(isToday: isDay7),
                    const SizedBox(height: 16),

                    // ── Optional 2x Rewarded Ad CTA (Days 1-6) ─────────────
                    if (!isDay7 &&
                        AdService.isRewardedReady &&
                        store.canWatchRewardedAd) ...[
                      GestureDetector(
                        onTap: () async {
                          final earned = await AdService.showRewardedAd();
                          if (!dialogContext.mounted) return;
                          if (earned) {
                            store.claimDailyReward(doubled: true);
                            HapticFeedback.mediumImpact();
                            CelebrationSound.play(store.activeCelebrationId);
                            Navigator.of(dialogContext).pop();
                          } else {
                            ScaffoldMessenger.of(dialogContext)
                              ..clearSnackBars()
                              ..showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Ad closed early — claim your reward below!',
                                  ),
                                ),
                              );
                          }
                        },
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          alignment: Alignment.center,
                          decoration: hardShadowCard(
                            color: AppColors.warningSubtle,
                            borderColor: palette.ink,
                            radius: 16,
                            shadowOffset: 4,
                          ),
                          child: Text(
                            'Claim 2× (+${rewardCoins * 2} 🪙) 🎬',
                            style: AppText.button.copyWith(
                              fontSize: 16,
                              color: AppColors.ink,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],

                    // ── Claim CTA ───────────────────────────────────────────
                    GestureDetector(
                      onTap: () {
                        store.claimDailyReward();
                        HapticFeedback.mediumImpact();
                        CelebrationSound.play(store.activeCelebrationId);
                        Navigator.of(dialogContext).pop();
                      },
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        alignment: Alignment.center,
                        decoration: hardShadowCard(
                          color: palette.primary,
                          borderColor: palette.ink,
                          radius: 16,
                          shadowOffset: 4,
                        ),
                        child: Text(
                          isDay7
                              ? 'Claim 1 🧊 Streak Freeze!'
                              : 'Claim +$rewardCoins 🪙!',
                          style: AppText.button,
                        ),
                      ),
                    ),
                  ],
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

class _DayRewardTile extends StatelessWidget {
  const _DayRewardTile({
    required this.day,
    required this.coins,
    required this.claimed,
    required this.isToday,
  });

  final int day;
  final int coins;
  final bool claimed;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final palette = AppThemePalette.of(context);
    final bgColor = claimed
        ? palette.accentSubtle
        : isToday
        ? AppColors.warningSubtle
        : palette.track;
    final borderColor = isToday
        ? palette.primary
        : claimed
        ? palette.accent
        : palette.borderSubtle;
    final textColor = isToday ? AppColors.ink : palette.ink;

    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: borderColor,
          width: isToday ? 2.5 : 1.5,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: isToday
                  ? palette.primary
                  : claimed
                  ? palette.accent
                  : palette.surface,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              isToday
                  ? 'TODAY'
                  : claimed
                  ? '✓'
                  : 'Day $day',
              style: AppText.label.copyWith(
                fontSize: 10,
                color: (isToday || claimed) ? Colors.white : palette.muted,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            claimed ? '✅' : '🪙',
            style: TextStyle(fontSize: claimed ? 18 : 20),
          ),
          const SizedBox(height: 2),
          Text(
            '+$coins',
            style: AppText.body.copyWith(
              fontSize: 14,
              color: claimed ? palette.muted : textColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _DaySevenCard extends StatelessWidget {
  const _DaySevenCard({required this.isToday});

  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final palette = AppThemePalette.of(context);
    final bgColor = isToday ? AppColors.creativeBg : palette.track;
    final borderColor = isToday ? palette.primary : palette.borderSubtle;
    final textColor = isToday ? AppColors.ink : palette.ink;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: borderColor,
          width: isToday ? 2.5 : 1.5,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.ink, width: 1.5),
            ),
            child: const Text('🧊', style: TextStyle(fontSize: 24)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isToday ? 'DAY 7 · TODAY!' : 'DAY 7 GRAND PRIZE',
                  style: AppText.section.copyWith(
                    fontSize: 11,
                    color: isToday ? palette.primary : palette.muted,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '1 Streak Freeze',
                  style: AppText.body.copyWith(fontSize: 15, color: textColor),
                ),
              ],
            ),
          ),
          const Text('🏆', style: TextStyle(fontSize: 22)),
        ],
      ),
    );
  }
}
