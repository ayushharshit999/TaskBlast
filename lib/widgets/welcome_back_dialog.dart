import 'package:flutter/material.dart';
import 'package:to_do_list/data/task_store.dart';
import 'package:to_do_list/theme/app_colors.dart';

/// Shows a guilt-free Welcome Back dialog when a user returns after missing a day.
Future<void> showWelcomeBackDialog(BuildContext context, TaskStore store) {
  final kind = store.pendingWelcomeBack;
  if (kind == WelcomeBackKind.none) return Future.value();

  final savedByFreeze = kind == WelcomeBackKind.streakSavedByFreeze;
  final currentStreak = store.streak;

  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Dismiss welcome back',
    barrierColor: AppColors.scrim,
    transitionDuration: const Duration(milliseconds: 220),
    pageBuilder: (dialogContext, animation, secondaryAnimation) {
      final palette = AppThemePalette.of(dialogContext);

      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Material(
            type: MaterialType.transparency,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 360),
              child: Container(
                padding: const EdgeInsets.all(22),
                decoration: hardShadowCard(
                  color: palette.surface,
                  borderColor: palette.ink,
                  radius: 26,
                  shadowOffset: 6,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: savedByFreeze
                            ? AppColors.creativeBg
                            : palette.accentSubtle,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: palette.ink, width: 1.5),
                      ),
                      child: Text(
                        savedByFreeze
                            ? '🧊 STREAK PROTECTED!'
                            : '🌱 FRESH START',
                        style: AppText.section.copyWith(
                          fontSize: 11,
                          color: savedByFreeze ? AppColors.ink : palette.ink,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      width: 68,
                      height: 68,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: savedByFreeze
                            ? AppColors.creativeBg
                            : AppColors.warningSubtle,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: palette.ink, width: 2),
                      ),
                      child: Text(
                        savedByFreeze ? '🧊' : '💛',
                        style: const TextStyle(fontSize: 34),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      savedByFreeze
                          ? 'Phew! Welcome Back, ${store.name}!'
                          : 'Welcome Back, ${store.name}!',
                      textAlign: TextAlign.center,
                      style: AppText.title.copyWith(color: palette.ink),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      savedByFreeze
                          ? 'You missed a day, and your Streak Freeze has your back — complete 1 mission today to keep your $currentStreak-day streak rolling!'
                          : 'Rest days happen — what matters is showing up today. Ready to start a fresh streak?',
                      textAlign: TextAlign.center,
                      style: AppText.greeting.copyWith(
                        fontSize: 14,
                        height: 1.4,
                        color: palette.muted,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: palette.track,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: palette.borderSubtle,
                          width: 1.5,
                        ),
                      ),
                      child: Text(
                        '✅ ${store.lifetimeCompleted} Lifetime Missions · Lvl ${store.level} · Best Streak: ${store.bestStreak} 🔥',
                        textAlign: TextAlign.center,
                        style: AppText.label.copyWith(
                          fontSize: 12,
                          color: palette.ink,
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    GestureDetector(
                      onTap: () {
                        store.acknowledgeWelcomeBack();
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
                          savedByFreeze ? 'Keep Rolling! 🚀' : 'Start Fresh! 🚀',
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
  ).whenComplete(store.acknowledgeWelcomeBack);
}
