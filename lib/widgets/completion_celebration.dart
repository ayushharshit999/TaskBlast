import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:to_do_list/theme/app_colors.dart';

/// Displays a brief, non-blocking confetti burst and celebratory banner
/// when a user completes a task.
OverlayEntry createCompletionCelebrationEntry({
  required String message,
  required int xp,
  int coins = 0,
  required VoidCallback onFinished,
}) {
  return OverlayEntry(
    builder: (context) => _CompletionCelebrationOverlay(
      message: message,
      xp: xp,
      coins: coins,
      onFinished: onFinished,
    ),
  );
}

class _CompletionCelebrationOverlay extends StatefulWidget {
  const _CompletionCelebrationOverlay({
    required this.message,
    required this.xp,
    required this.coins,
    required this.onFinished,
  });

  final String message;
  final int xp;
  final int coins;
  final VoidCallback onFinished;

  @override
  State<_CompletionCelebrationOverlay> createState() =>
      _CompletionCelebrationOverlayState();
}

class _CompletionCelebrationOverlayState
    extends State<_CompletionCelebrationOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final List<_Particle> _particles;

  @override
  void initState() {
    super.initState();
    _particles = _generateParticles();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          widget.onFinished();
        }
      });
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  List<_Particle> _generateParticles() {
    const palette = [
      AppColors.primary,
      AppColors.accent,
      AppColors.warning,
      AppColors.creativeAccent,
      AppColors.personalAccent,
    ];
    final rng = math.Random(42);
    return List.generate(22, (i) {
      final angle = -math.pi + (rng.nextDouble() * math.pi * 2);
      final speed = 90 + rng.nextDouble() * 170;
      return _Particle(
        angle: angle,
        speed: speed,
        size: 6 + rng.nextDouble() * 6,
        color: palette[i % palette.length],
        rotationSpeed: (rng.nextDouble() - 0.5) * 8,
        isCircle: i.isEven,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;

    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final t = _controller.value;

          // Banner entrance (0.0 -> 0.18), hold (0.18 -> 0.80), exit (0.80 -> 1.0)
          final double slideIn = Curves.easeOutBack.transform(
            (t / 0.18).clamp(0.0, 1.0),
          );
          final double fadeOut = t > 0.80
              ? 1.0 - Curves.easeIn.transform(((t - 0.80) / 0.20).clamp(0.0, 1.0))
              : 1.0;
          final double particleProgress = (t / 0.72).clamp(0.0, 1.0);

          return Stack(
            children: [
              if (particleProgress < 1.0)
                Positioned.fill(
                  child: CustomPaint(
                    painter: _ConfettiPainter(
                      particles: _particles,
                      progress: particleProgress,
                      originY: topInset + 56,
                    ),
                  ),
                ),
              Positioned(
                top: topInset + 12,
                left: 20,
                right: 20,
                child: Opacity(
                  opacity: (slideIn.clamp(0.0, 1.0) * fadeOut).clamp(0.0, 1.0),
                  child: Transform.translate(
                    offset: Offset(0, (1.0 - slideIn) * -28),
                    child: Transform.scale(
                      scale: 0.88 + (0.12 * slideIn),
                      child: child,
                    ),
                  ),
                ),
              ),
            ],
          );
        },
        child: Material(
          type: MaterialType.transparency,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                decoration: hardShadowCard(
                  color: AppColors.accentSubtle,
                  radius: 18,
                  shadowOffset: 4,
                  borderColor: AppColors.ink,
                  borderWidth: 2,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.ink, width: 1.5),
                      ),
                      child: const Text('🎉', style: TextStyle(fontSize: 18)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        widget.message,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.body.copyWith(fontSize: 15),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.accent,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: AppColors.ink, width: 1.5),
                      ),
                      child: Text(
                        '+${widget.xp} XP',
                        style: AppText.label.copyWith(
                          fontSize: 12,
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    if (widget.coins > 0) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.warningSubtle,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: AppColors.ink, width: 1.5),
                        ),
                        child: Text(
                          '+${widget.coins} 🪙',
                          style: AppText.label.copyWith(
                            fontSize: 12,
                            color: AppColors.ink,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Particle {
  const _Particle({
    required this.angle,
    required this.speed,
    required this.size,
    required this.color,
    required this.rotationSpeed,
    required this.isCircle,
  });

  final double angle;
  final double speed;
  final double size;
  final Color color;
  final double rotationSpeed;
  final bool isCircle;
}

class _ConfettiPainter extends CustomPainter {
  const _ConfettiPainter({
    required this.particles,
    required this.progress,
    required this.originY,
  });

  final List<_Particle> particles;
  final double progress;
  final double originY;

  @override
  void paint(Canvas canvas, Size size) {
    final origin = Offset(size.width / 2, originY);
    final eased = Curves.easeOutCubic.transform(progress);
    final opacity = (1.0 - Curves.easeIn.transform(progress)).clamp(0.0, 1.0);
    final gravity = 180 * progress * progress;

    for (final p in particles) {
      final dx = math.cos(p.angle) * p.speed * eased;
      final dy = math.sin(p.angle) * p.speed * eased * 0.65 + gravity;
      final pos = origin + Offset(dx, dy);

      final paint = Paint()
        ..color = p.color.withValues(alpha: opacity)
        ..style = PaintingStyle.fill;

      canvas.save();
      canvas.translate(pos.dx, pos.dy);
      canvas.rotate(p.rotationSpeed * progress);

      if (p.isCircle) {
        canvas.drawCircle(Offset.zero, p.size * 0.45, paint);
      } else {
        final rect = Rect.fromCenter(
          center: Offset.zero,
          width: p.size,
          height: p.size * 0.65,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(rect, const Radius.circular(2)),
          paint,
        );
      }

      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
