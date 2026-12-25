import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:to_do_list/data/task_store.dart';
import 'package:to_do_list/models/shop_models.dart';
import 'package:to_do_list/screens/profile_screen.dart';
import 'package:to_do_list/services/ad_service.dart';
import 'package:to_do_list/services/celebration_sound.dart';
import 'package:to_do_list/theme/app_colors.dart';
import 'package:to_do_list/widgets/coin_pill.dart';

class ShopScreen extends StatefulWidget {
  const ShopScreen({super.key, required this.store});

  final TaskStore store;

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  NativeAd? _nativeAd;
  bool _nativeAdLoaded = false;

  @override
  void initState() {
    super.initState();
    AdService.loadRewardedAd();
    if (AdService.isSupportedPlatform) {
      _loadNativeAd();
    }
  }

  void _loadNativeAd() {
    final ad = NativeAd(
      adUnitId: AdService.nativeAdUnitId,
      request: const AdRequest(),
      nativeTemplateStyle: NativeTemplateStyle(
        templateType: TemplateType.small,
        mainBackgroundColor: AppColors.surface,
        cornerRadius: 18,
        callToActionTextStyle: NativeTemplateTextStyle(
          textColor: Colors.white,
          backgroundColor: AppColors.primary,
          style: NativeTemplateFontStyle.bold,
          size: 13,
        ),
        primaryTextStyle: NativeTemplateTextStyle(
          textColor: AppColors.ink,
          style: NativeTemplateFontStyle.bold,
          size: 14,
        ),
        secondaryTextStyle: NativeTemplateTextStyle(
          textColor: AppColors.muted,
          style: NativeTemplateFontStyle.normal,
          size: 12,
        ),
      ),
      listener: NativeAdListener(
        onAdLoaded: (ad) {
          if (!mounted) {
            ad.dispose();
            return;
          }
          setState(() => _nativeAdLoaded = true);
        },
        onAdFailedToLoad: (ad, _) {
          ad.dispose();
          if (mounted) {
            setState(() {
              _nativeAd = null;
              _nativeAdLoaded = false;
            });
          }
        },
      ),
    );
    _nativeAd = ad;
    ad.load();
  }

  @override
  void dispose() {
    _nativeAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final powerUps = shopCatalog
        .where((i) => i.category == ShopCategory.powerUp)
        .toList();
    final frames = shopCatalog
        .where((i) => i.category == ShopCategory.frame)
        .toList();
    final avatars = shopCatalog
        .where((i) => i.category == ShopCategory.avatar)
        .toList();
    final celebrations = shopCatalog
        .where((i) => i.category == ShopCategory.celebration)
        .toList();
    final themes = shopCatalog
        .where((i) => i.category == ShopCategory.theme)
        .toList();
    final palette = AppThemePalette.of(context);

    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: palette.canvas,
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
              children: [
                Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.of(context).pop(),
                      child: Container(
                        width: 44,
                        height: 44,
                        alignment: Alignment.center,
                        decoration: hardShadowCard(
                          color: palette.surface,
                          borderColor: palette.ink,
                          radius: 14,
                          shadowOffset: 3,
                        ),
                        child: Icon(
                          Icons.arrow_back_rounded,
                          color: palette.ink,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Quest Shop 🛒',
                        style: AppText.title.copyWith(color: palette.ink),
                      ),
                    ),
                    CoinPill(coins: store.coins),
                  ],
                ),
                const SizedBox(height: 20),

                // ── Power-Ups ──────────────────────────────────────────────
                Text(
                  'POWER-UPS ⚡',
                  style: AppText.section.copyWith(color: palette.muted),
                ),
                const SizedBox(height: 10),
                _RenameHeroCard(
                  currentName: store.name,
                  onTap: () => showEditNameDialog(context, store),
                ),
                const SizedBox(height: 10),
                _WatchAdCard(
                  remaining: store.remainingDailyAdRewards,
                  onTap: () => _handleWatchAd(context),
                ),
                const SizedBox(height: 10),
                for (final item in powerUps) ...[
                  _PowerUpCard(
                    item: item,
                    ownedCount: item.id == 'streak_freeze'
                        ? store.streakFreezes
                        : 0,
                    canAfford: store.coins >= item.price,
                    onBuy: () => _handlePurchase(context, item),
                  ),
                  const SizedBox(height: 10),
                ],

                if (_nativeAdLoaded && _nativeAd != null) ...[
                  const SizedBox(height: 8),
                  Container(
                    height: 112,
                    clipBehavior: Clip.hardEdge,
                    decoration: hardShadowCard(
                      color: AppColors.surface,
                      borderColor: palette.ink,
                      radius: 20,
                      shadowOffset: 4,
                    ),
                    child: AdWidget(ad: _nativeAd!),
                  ),
                  const SizedBox(height: 8),
                ],

                const SizedBox(height: 14),

                // ── Avatar Frames ──────────────────────────────────────────
                const Text('AVATAR FRAMES ✨', style: AppText.section),
                const SizedBox(height: 10),
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.88,
                  children: [
                    for (final item in frames)
                      _CosmeticCard(
                        item: item,
                        unlocked: store.isItemUnlocked(item),
                        equipped: store.activeFrameId == item.id,
                        canAfford: store.coins >= item.price,
                        preview: AvatarBadge(
                          size: 52,
                          emojiSize: 26,
                          emoji: store.avatar,
                          frameId: item.id,
                        ),
                        onTap: () => _handleCosmeticTap(context, item),
                      ),
                  ],
                ),

                const SizedBox(height: 22),

                // ── Premium Avatars ────────────────────────────────────────
                const Text('PREMIUM AVATARS 🎭', style: AppText.section),
                const SizedBox(height: 10),
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.88,
                  children: [
                    for (final item in avatars)
                      _CosmeticCard(
                        item: item,
                        unlocked: store.isItemUnlocked(item),
                        equipped: store.avatar == item.emoji,
                        canAfford: store.coins >= item.price,
                        preview: AvatarBadge(
                          size: 52,
                          emojiSize: 26,
                          emoji: item.emoji,
                          frameId: store.activeFrameId,
                        ),
                        onTap: () => _handleCosmeticTap(context, item),
                      ),
                  ],
                ),

                const SizedBox(height: 22),

                // ── Celebration Styles ─────────────────────────────────────
                const Text('CELEBRATION STYLES 🎊', style: AppText.section),
                const SizedBox(height: 10),
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.88,
                  children: [
                    for (final item in celebrations)
                      _CosmeticCard(
                        item: item,
                        unlocked: store.isItemUnlocked(item),
                        equipped: store.activeCelebrationId == item.id,
                        canAfford: store.coins >= item.price,
                        preview: Container(
                          width: 52,
                          height: 52,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: AppColors.primarySubtle,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.ink,
                              width: 2,
                            ),
                          ),
                          child: Text(
                            item.emoji,
                            style: const TextStyle(fontSize: 26),
                          ),
                        ),
                        onTap: () => _handleCosmeticTap(context, item),
                      ),
                  ],
                ),

                const SizedBox(height: 22),

                // ── App Themes ─────────────────────────────────────────────
                Text(
                  'APP THEMES 🎨',
                  style: AppText.section.copyWith(color: palette.muted),
                ),
                const SizedBox(height: 10),
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.88,
                  children: [
                    for (final item in themes)
                      _CosmeticCard(
                        item: item,
                        unlocked: store.isItemUnlocked(item),
                        equipped: store.activeThemeId == item.id,
                        canAfford: store.coins >= item.price,
                        preview: Container(
                          width: 52,
                          height: 52,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              colors:
                                  item.frameColors ??
                                  const [AppColors.canvas, AppColors.primary],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            border: Border.all(color: palette.ink, width: 2),
                          ),
                          child: Text(
                            item.emoji,
                            style: const TextStyle(fontSize: 24),
                          ),
                        ),
                        onTap: () => _handleCosmeticTap(context, item),
                      ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _handleWatchAd(BuildContext context) async {
    final store = widget.store;
    if (!store.canWatchRewardedAd) {
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          const SnackBar(
            content: Text(
              'Daily limit of ${TaskStore.maxDailyAdRewards} ads reached! Come back tomorrow 🪙',
            ),
          ),
        );
      return;
    }

    final earned = await AdService.showRewardedAd();
    if (!context.mounted) return;
    if (earned) {
      final gained = store.claimAdReward();
      HapticFeedback.mediumImpact();
      CelebrationSound.play(store.activeCelebrationId);
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          SnackBar(content: Text('🎬 +$gained 🪙 earned!')),
        );
    } else {
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          const SnackBar(
            content: Text('Ad is loading — try again in a moment!'),
          ),
        );
    }
  }

  void _handlePurchase(BuildContext context, ShopItem item) {
    final store = widget.store;
    final ok = store.purchaseItem(item);
    HapticFeedback.lightImpact();
    if (ok && item.category == ShopCategory.celebration) {
      CelebrationSound.play(item.id);
    }
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(
            ok
                ? '${item.emoji} Bought ${item.title}!'
                : 'Need ${item.price - store.coins} more coins 🪙',
          ),
          action: (!ok && store.canWatchRewardedAd)
              ? SnackBarAction(
                  label: 'Watch Ad (+${TaskStore.adRewardCoins} 🪙)',
                  onPressed: () => _handleWatchAd(context),
                )
              : null,
        ),
      );
  }

  void _handleCosmeticTap(BuildContext context, ShopItem item) {
    final store = widget.store;
    if (store.isItemUnlocked(item)) {
      store.equipItem(item);
      HapticFeedback.lightImpact();
      if (item.category == ShopCategory.celebration) {
        CelebrationSound.play(item.id);
      }
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          SnackBar(content: Text('${item.emoji} Equipped ${item.title}!')),
        );
      return;
    }
    _handlePurchase(context, item);
  }
}

class _WatchAdCard extends StatelessWidget {
  const _WatchAdCard({required this.remaining, required this.onTap});

  final int remaining;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = AppThemePalette.of(context);
    final available = remaining > 0;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: hardShadowCard(
          color: palette.surface,
          borderColor: palette.ink,
          radius: 20,
          shadowOffset: 4,
        ),
        child: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: palette.primarySubtle,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: palette.ink, width: 2),
              ),
              child: const Text('🎬', style: TextStyle(fontSize: 24)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Watch Ad for Coins',
                    style: AppText.body.copyWith(
                      fontSize: 15,
                      color: palette.ink,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    available
                        ? '$remaining/${TaskStore.maxDailyAdRewards} left today'
                        : 'Daily limit reached · Back tomorrow',
                    style: AppText.greeting.copyWith(
                      fontSize: 12,
                      color: palette.muted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: available ? AppColors.warningSubtle : AppColors.disabled,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.ink, width: 2),
              ),
              child: Text(
                '+${TaskStore.adRewardCoins} 🪙',
                style: AppText.label.copyWith(
                  fontSize: 13,
                  color: available ? AppColors.ink : AppColors.disabledText,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RenameHeroCard extends StatelessWidget {
  const _RenameHeroCard({required this.currentName, required this.onTap});

  final String currentName;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = AppThemePalette.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: hardShadowCard(
          color: palette.surface,
          borderColor: palette.ink,
          radius: 20,
          shadowOffset: 4,
        ),
        child: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: palette.accentSubtle,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: palette.ink, width: 2),
              ),
              child: const Text('✏️', style: TextStyle(fontSize: 24)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Change Hero Name',
                    style: AppText.body.copyWith(
                      fontSize: 15,
                      color: palette.ink,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'Current: $currentName',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.greeting.copyWith(
                      fontSize: 12,
                      color: palette.muted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.accentSubtle,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.ink, width: 2),
              ),
              child: Text(
                '0 🪙',
                style: AppText.label.copyWith(
                  fontSize: 13,
                  color: AppColors.ink,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PowerUpCard extends StatelessWidget {
  const _PowerUpCard({
    required this.item,
    required this.ownedCount,
    required this.canAfford,
    required this.onBuy,
  });

  final ShopItem item;
  final int ownedCount;
  final bool canAfford;
  final VoidCallback onBuy;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: hardShadowCard(
        color: AppColors.surface,
        radius: 20,
        shadowOffset: 4,
      ),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.creativeBg,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.ink, width: 2),
            ),
            child: Text(item.emoji, style: const TextStyle(fontSize: 26)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        item.title,
                        style: AppText.body.copyWith(fontSize: 15),
                      ),
                    ),
                    if (ownedCount > 0) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.creativeBg,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: AppColors.ink, width: 1.5),
                        ),
                        child: Text(
                          'Owned: $ownedCount',
                          style: AppText.label.copyWith(fontSize: 11),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  item.description,
                  style: AppText.greeting.copyWith(fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          GestureDetector(
            onTap: onBuy,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: canAfford ? AppColors.warningSubtle : AppColors.disabled,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.ink, width: 2),
              ),
              child: Text(
                '${item.price} 🪙',
                style: AppText.label.copyWith(
                  fontSize: 13,
                  color: canAfford ? AppColors.ink : AppColors.disabledText,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CosmeticCard extends StatelessWidget {
  const _CosmeticCard({
    required this.item,
    required this.unlocked,
    required this.equipped,
    required this.canAfford,
    required this.preview,
    required this.onTap,
  });

  final ShopItem item;
  final bool unlocked;
  final bool equipped;
  final bool canAfford;
  final Widget preview;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = AppThemePalette.of(context);
    final bgColor = equipped
        ? palette.accentSubtle
        : unlocked
        ? palette.surface
        : palette.surface;

    final String ctaText;
    final Color ctaColor;
    if (equipped) {
      ctaText = 'Equipped ✓';
      ctaColor = palette.accent;
    } else if (unlocked) {
      ctaText = 'Equip';
      ctaColor = palette.surface;
    } else {
      ctaText = '${item.price} 🪙';
      ctaColor = canAfford ? AppColors.warningSubtle : AppColors.disabled;
    }

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: hardShadowCard(
          color: bgColor,
          radius: 20,
          shadowOffset: 4,
          borderColor: equipped ? palette.accent : palette.ink,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            preview,
            const SizedBox(height: 8),
            Text(
              item.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: AppText.label.copyWith(fontSize: 13, color: palette.ink),
            ),
            const SizedBox(height: 2),
            Text(
              item.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: AppText.greeting.copyWith(
                fontSize: 11,
                color: palette.muted,
              ),
            ),
            const Spacer(),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 6),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: ctaColor,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: palette.ink, width: 1.5),
              ),
              child: Text(
                ctaText,
                style: AppText.label.copyWith(
                  fontSize: 12,
                  color: equipped
                      ? Colors.white
                      : unlocked
                      ? palette.ink
                      : !canAfford
                      ? AppColors.disabledText
                      : AppColors.ink,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
