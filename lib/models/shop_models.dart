import 'package:flutter/material.dart';
import 'package:to_do_list/theme/app_colors.dart';

enum ShopCategory { powerUp, avatar, frame, celebration, theme }

class ShopItem {
  const ShopItem({
    required this.id,
    required this.title,
    required this.description,
    required this.emoji,
    required this.price,
    required this.category,
    this.frameColors,
  });

  final String id;
  final String title;
  final String description;
  final String emoji;
  final int price;
  final ShopCategory category;
  final List<Color>? frameColors;
}

const defaultFrameId = 'frame_default';
const defaultCelebrationId = 'celebration_confetti';
const defaultThemeId = 'theme_classic';

const shopCatalog = <ShopItem>[
  // Power-ups
  ShopItem(
    id: 'streak_freeze',
    title: 'Streak Freeze',
    description: 'Protects your streak if you miss 1 day.',
    emoji: '🧊',
    price: 75,
    category: ShopCategory.powerUp,
  ),

  // Avatar frames
  ShopItem(
    id: defaultFrameId,
    title: 'Classic Peach',
    description: 'Default TaskBlast ring.',
    emoji: '🍑',
    price: 0,
    category: ShopCategory.frame,
    frameColors: [Color(0xFFFFB088), AppColors.primary],
  ),
  ShopItem(
    id: 'frame_gold',
    title: 'Solar Gold',
    description: 'Warm golden champion ring.',
    emoji: '✨',
    price: 80,
    category: ShopCategory.frame,
    frameColors: [Color(0xFFFDE047), Color(0xFFF59E0B)],
  ),
  ShopItem(
    id: 'frame_mint',
    title: 'Mint Surge',
    description: 'Fresh neon mint gradient.',
    emoji: '⚡',
    price: 90,
    category: ShopCategory.frame,
    frameColors: [Color(0xFF6EE7B7), Color(0xFF10B981)],
  ),
  ShopItem(
    id: 'frame_galaxy',
    title: 'Galaxy Pulse',
    description: 'Deep violet & sky aura.',
    emoji: '🌌',
    price: 120,
    category: ShopCategory.frame,
    frameColors: [Color(0xFF8B5CF6), Color(0xFF0EA5E9)],
  ),
  ShopItem(
    id: 'frame_fire',
    title: 'Inferno',
    description: 'Hot coral & flame ring.',
    emoji: '🔥',
    price: 150,
    category: ShopCategory.frame,
    frameColors: [Color(0xFFFF4181), Color(0xFFF59E0B)],
  ),

  // Premium avatars
  ShopItem(
    id: 'avatar_alien',
    title: 'Pixel Alien',
    description: 'Cosmic mission specialist.',
    emoji: '👾',
    price: 60,
    category: ShopCategory.avatar,
  ),
  ShopItem(
    id: 'avatar_robot',
    title: 'Robo Buddy',
    description: 'Zero-procrastination unit.',
    emoji: '🤖',
    price: 70,
    category: ShopCategory.avatar,
  ),
  ShopItem(
    id: 'avatar_dragon',
    title: 'Dragon',
    description: 'Mythic fire-breathing ally.',
    emoji: '🐉',
    price: 80,
    category: ShopCategory.avatar,
  ),
  ShopItem(
    id: 'avatar_wizard',
    title: 'Quest Wizard',
    description: 'Master of focus spells.',
    emoji: '🧙',
    price: 100,
    category: ShopCategory.avatar,
  ),
  ShopItem(
    id: 'avatar_crown',
    title: 'Royal Crown',
    description: 'For true TaskBlast champions.',
    emoji: '👑',
    price: 150,
    category: ShopCategory.avatar,
  ),

  // Celebration styles
  ShopItem(
    id: defaultCelebrationId,
    title: 'Classic Confetti',
    description: 'Playful shapes & sparkles.',
    emoji: '🎉',
    price: 0,
    category: ShopCategory.celebration,
  ),
  ShopItem(
    id: 'celebration_stars',
    title: 'Starburst',
    description: 'Golden & neon shooting stars.',
    emoji: '⭐',
    price: 100,
    category: ShopCategory.celebration,
  ),
  ShopItem(
    id: 'celebration_fire',
    title: 'Blaze',
    description: 'Fiery embers & sparks.',
    emoji: '🔥',
    price: 120,
    category: ShopCategory.celebration,
  ),
  ShopItem(
    id: 'celebration_hearts',
    title: 'Heart Pop',
    description: 'Sweet floating hearts.',
    emoji: '💖',
    price: 120,
    category: ShopCategory.celebration,
  ),
  ShopItem(
    id: 'celebration_coins',
    title: 'Coin Shower',
    description: 'Raining gold coins!',
    emoji: '🪙',
    price: 150,
    category: ShopCategory.celebration,
  ),

  // App themes
  ShopItem(
    id: defaultThemeId,
    title: 'Classic Cream',
    description: 'Warm cream & hot pink.',
    emoji: '🥐',
    price: 0,
    category: ShopCategory.theme,
    frameColors: [Color(0xFFFBF6EE), Color(0xFFFF4181)],
  ),
  ShopItem(
    id: 'theme_mint',
    title: 'Matcha Mint',
    description: 'Fresh mint & sky accents.',
    emoji: '🍵',
    price: 150,
    category: ShopCategory.theme,
    frameColors: [Color(0xFFECFDF5), Color(0xFF10B981)],
  ),
  ShopItem(
    id: 'theme_ocean',
    title: 'Oceanic',
    description: 'Cool sky blue & violet.',
    emoji: '🌊',
    price: 180,
    category: ShopCategory.theme,
    frameColors: [Color(0xFFEFF6FF), Color(0xFF0EA5E9)],
  ),
  ShopItem(
    id: 'theme_cyber',
    title: 'Cyber Pink',
    description: 'Vibrant pink & lavender.',
    emoji: '👾',
    price: 200,
    category: ShopCategory.theme,
    frameColors: [Color(0xFFFDF2F8), Color(0xFFEC4899)],
  ),
  ShopItem(
    id: 'theme_midnight',
    title: 'Midnight Dark',
    description: 'Sleek dark mode quest.',
    emoji: '🌙',
    price: 250,
    category: ShopCategory.theme,
    frameColors: [Color(0xFF141720), Color(0xFFFF4181)],
  ),
];

List<Color> frameColorsFor(String frameId) {
  for (final item in shopCatalog) {
    if (item.id == frameId && item.frameColors != null) {
      return item.frameColors!;
    }
  }
  return const [Color(0xFFFFB088), AppColors.primary];
}
