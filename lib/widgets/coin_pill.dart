import 'package:flutter/material.dart';
import 'package:to_do_list/theme/app_colors.dart';

/// Neo-brutalist pill displaying the user's current coin balance.
class CoinPill extends StatelessWidget {
  const CoinPill({
    super.key,
    required this.coins,
    this.onTap,
  });

  final int coins;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final pill = Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.warningSubtle,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.ink, width: 2),
        boxShadow: const [
          BoxShadow(
            color: AppColors.ink,
            offset: Offset(0, 2),
            blurRadius: 0,
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('🪙', style: TextStyle(fontSize: 15)),
          const SizedBox(width: 5),
          Text(
            '$coins',
            style: AppText.label.copyWith(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: AppColors.ink,
            ),
          ),
        ],
      ),
    );

    if (onTap == null) return pill;
    return Semantics(
      button: true,
      label: 'Coins: $coins',
      child: GestureDetector(onTap: onTap, child: pill),
    );
  }
}
