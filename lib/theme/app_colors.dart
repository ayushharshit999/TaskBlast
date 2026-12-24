import 'package:flutter/material.dart';

/// Visual design tokens for TaskBlast — "Playful Neo-Brutalist" design system.
/// Verified from Figma file: p8iGrmQqf2mZHLUL7JrtVq
abstract final class AppColors {
  // ── Backgrounds ──────────────────────────────────────────────────────────
  static const canvas = Color(0xFFFBF6EE);        // warm cream canvas (screen bg)
  static const surface = Color(0xFFFFFFFF);        // pure white card surface
  static const surfaceTint = Color(0xFFFFFDF9);    // subtle warm white

  // ── Text & Borders ────────────────────────────────────────────────────────
  static const ink = Color(0xFF2C3038);            // charcoal – borders/shadows/text
  static const muted = Color(0xFF6B7280);          // secondary text
  static const subtle = Color(0xFF9CA3AF);         // placeholder/tertiary text
  static const borderSubtle = Color(0xFFE5DDCB);   // subtle cream border

  // ── Brand ─────────────────────────────────────────────────────────────────
  static const primary = Color(0xFFFF4181);        // hot pink – FAB, CTAs, active states
  static const primaryHover = Color(0xFFE11D48);   // deeper pink on press
  static const primarySubtle = Color(0xFFFCE7EB);  // light pink tint

  // ── Accent (Completion / Success / Study) ─────────────────────────────────
  static const accent = Color(0xFF10B981);         // mint green – checkmark, XP bar
  static const accentSubtle = Color(0xFFD1FAE5);   // light mint tint

  // ── Semantic ──────────────────────────────────────────────────────────────
  static const danger = Color(0xFFF43F5E);         // error state / health category
  static const dangerSubtle = Color(0xFFFFE4E6);   // light coral (health bg / streak)
  static const warning = Color(0xFFF59E0B);        // chores accent / "Normal" priority
  static const warningSubtle = Color(0xFFFEF3C7);  // light yellow (chores bg)

  // ── Progress / Misc UI ────────────────────────────────────────────────────
  static const track = Color(0xFFF2EBDC);          // progress/XP bar track
  static const scrim = Color(0x732C3038);          // 45% dark scrim overlay
  static const disabled = Color(0xFFE5DDCB);       // disabled button bg
  static const disabledText = Color(0xFF9CA3AF);   // disabled text

  // ── Category accent colors (border, chip active, icon tint) ──────────────
  static const studyAccent    = Color(0xFF10B981); // mint green
  static const creativeAccent = Color(0xFF0EA5E9); // sky blue
  static const choresAccent   = Color(0xFFF59E0B); // amber
  static const healthAccent   = Color(0xFFF43F5E); // coral/red
  static const personalAccent = Color(0xFF8B5CF6); // violet/lavender

  // ── Category background tints (card/chip background fill) ────────────────
  static const studyBg    = Color(0xFFD1FAE5);     // mint-100
  static const creativeBg = Color(0xFFE0F2FE);     // sky-100
  static const choresBg   = Color(0xFFFEF3C7);     // yellow-100
  static const healthBg   = Color(0xFFFFE4E6);     // rose-100
  static const personalBg = Color(0xFFEDE9FE);     // violet-100

  // ── Priority colors ───────────────────────────────────────────────────────
  static const priorityHighBg   = Color(0xFFFFE4E6); // coral tint
  static const priorityHighText = Color(0xFFF43F5E);
  static const priorityMedBg   = Color(0xFFFEF3C7);  // yellow tint
  static const priorityMedText = Color(0xFFF59E0B);
  static const priorityLowBg   = Color(0xFFD1FAE5);  // mint tint
  static const priorityLowText = Color(0xFF10B981);

  // ── Color swatch picker for Add Category ─────────────────────────────────
  static const swatches = <Color>[
    studyAccent,
    creativeAccent,
    choresAccent,
    healthAccent,
    personalAccent,
    primary,
    Color(0xFF3B82F6), // blue
    Color(0xFFEC4899), // pink-500
  ];

  // ── Backward-compat aliases ───────────────────────────────────────────────
  static const cream     = canvas;
  static const coral     = primary;
  static const coralDark = primaryHover;
  static const card      = surface;
  static const streak    = dangerSubtle;  // streak pill bg (warm coral tint)
  static const quote     = surfaceTint;   // quote card bg

  /// Returns the category card background color for a given accent color.
  /// Falls back to a computed tint for user-created custom categories.
  static Color categoryBg(Color accentColor) {
    final argb = accentColor.toARGB32();
    if (argb == studyAccent.toARGB32())    return studyBg;
    if (argb == creativeAccent.toARGB32()) return creativeBg;
    if (argb == choresAccent.toARGB32())   return choresBg;
    if (argb == healthAccent.toARGB32())   return healthBg;
    if (argb == personalAccent.toARGB32()) return personalBg;
    if (argb == primary.toARGB32())        return primarySubtle;
    // For custom categories, derive a soft tint
    return accentColor.withValues(alpha: 0.15);
  }
}

/// Neo-brutalist hard-shadow card decoration.
/// [shadowOffset] defaults to 4px; use 6 for elevated CTAs.
BoxDecoration hardShadowCard({
  Color color = AppColors.surface,
  double radius = 16,
  double shadowOffset = 4,
  Color borderColor = AppColors.ink,
  double borderWidth = 2,
}) =>
    BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: borderColor, width: borderWidth),
      boxShadow: [
        BoxShadow(
          color: borderColor,
          offset: Offset(0, shadowOffset),
          blurRadius: 0,
        ),
      ],
    );

abstract final class AppText {
  static const family = 'Nunito';

  static const logo = TextStyle(
    fontFamily: family,
    fontSize: 28,
    height: 1.15,
    fontWeight: FontWeight.w800,
    color: AppColors.ink,
  );

  static const greeting = TextStyle(
    fontFamily: family,
    fontSize: 14,
    height: 1.25,
    fontWeight: FontWeight.w600,
    color: AppColors.muted,
  );

  static const title = TextStyle(
    fontFamily: family,
    fontSize: 20,
    height: 1.2,
    fontWeight: FontWeight.w800,
    color: AppColors.ink,
  );

  static const section = TextStyle(
    fontFamily: family,
    fontSize: 13,
    height: 1.2,
    letterSpacing: 0.5,
    fontWeight: FontWeight.w700,
    color: AppColors.muted,
  );

  static const body = TextStyle(
    fontFamily: family,
    fontSize: 16,
    height: 1.25,
    fontWeight: FontWeight.w700,
    color: AppColors.ink,
  );

  static const label = TextStyle(
    fontFamily: family,
    fontSize: 13,
    height: 1.2,
    fontWeight: FontWeight.w700,
    color: AppColors.ink,
  );

  static const button = TextStyle(
    fontFamily: family,
    fontSize: 18,
    height: 1.1,
    fontWeight: FontWeight.w800,
    color: Colors.white,
  );
}

/// Theme-aware color palette injected via [ThemeData.extensions].
class AppThemePalette extends ThemeExtension<AppThemePalette> {
  const AppThemePalette({
    required this.id,
    required this.isDark,
    required this.canvas,
    required this.surface,
    required this.ink,
    required this.muted,
    required this.primary,
    required this.primarySubtle,
    required this.accent,
    required this.accentSubtle,
    required this.track,
    required this.borderSubtle,
  });

  final String id;
  final bool isDark;
  final Color canvas;
  final Color surface;
  final Color ink;
  final Color muted;
  final Color primary;
  final Color primarySubtle;
  final Color accent;
  final Color accentSubtle;
  final Color track;
  final Color borderSubtle;

  static const classic = AppThemePalette(
    id: 'theme_classic',
    isDark: false,
    canvas: AppColors.canvas,
    surface: AppColors.surface,
    ink: AppColors.ink,
    muted: AppColors.muted,
    primary: AppColors.primary,
    primarySubtle: AppColors.primarySubtle,
    accent: AppColors.accent,
    accentSubtle: AppColors.accentSubtle,
    track: AppColors.track,
    borderSubtle: AppColors.borderSubtle,
  );

  static const mint = AppThemePalette(
    id: 'theme_mint',
    isDark: false,
    canvas: Color(0xFFECFDF5),
    surface: Color(0xFFFFFFFF),
    ink: Color(0xFF1E293B),
    muted: Color(0xFF64748B),
    primary: Color(0xFF10B981),
    primarySubtle: Color(0xFFD1FAE5),
    accent: Color(0xFF0EA5E9),
    accentSubtle: Color(0xFFE0F2FE),
    track: Color(0xFFD1FAE5),
    borderSubtle: Color(0xFFA7F3D0),
  );

  static const ocean = AppThemePalette(
    id: 'theme_ocean',
    isDark: false,
    canvas: Color(0xFFEFF6FF),
    surface: Color(0xFFFFFFFF),
    ink: Color(0xFF1E293B),
    muted: Color(0xFF64748B),
    primary: Color(0xFF0EA5E9),
    primarySubtle: Color(0xFFE0F2FE),
    accent: Color(0xFF8B5CF6),
    accentSubtle: Color(0xFFEDE9FE),
    track: Color(0xFFDBEAFE),
    borderSubtle: Color(0xFFBFDBFE),
  );

  static const cyber = AppThemePalette(
    id: 'theme_cyber',
    isDark: false,
    canvas: Color(0xFFFDF2F8),
    surface: Color(0xFFFFFFFF),
    ink: Color(0xFF2C1E38),
    muted: Color(0xFF7C5C8A),
    primary: Color(0xFFEC4899),
    primarySubtle: Color(0xFFFCE7F3),
    accent: Color(0xFF8B5CF6),
    accentSubtle: Color(0xFFEDE9FE),
    track: Color(0xFFFBCFE8),
    borderSubtle: Color(0xFFF5D0FE),
  );

  static const midnight = AppThemePalette(
    id: 'theme_midnight',
    isDark: true,
    canvas: Color(0xFF141720),
    surface: Color(0xFF1E2330),
    ink: Color(0xFFF3F4F6),
    muted: Color(0xFF9CA3AF),
    primary: Color(0xFFFF4181),
    primarySubtle: Color(0xFF3B1D2E),
    accent: Color(0xFF10B981),
    accentSubtle: Color(0xFF12352B),
    track: Color(0xFF2A3042),
    borderSubtle: Color(0xFF2E3548),
  );

  static AppThemePalette forId(String id) {
    return switch (id) {
      'theme_mint' => mint,
      'theme_ocean' => ocean,
      'theme_cyber' => cyber,
      'theme_midnight' => midnight,
      _ => classic,
    };
  }

  static AppThemePalette of(BuildContext context) {
    return Theme.of(context).extension<AppThemePalette>() ?? classic;
  }

  @override
  AppThemePalette copyWith({
    String? id,
    bool? isDark,
    Color? canvas,
    Color? surface,
    Color? ink,
    Color? muted,
    Color? primary,
    Color? primarySubtle,
    Color? accent,
    Color? accentSubtle,
    Color? track,
    Color? borderSubtle,
  }) {
    return AppThemePalette(
      id: id ?? this.id,
      isDark: isDark ?? this.isDark,
      canvas: canvas ?? this.canvas,
      surface: surface ?? this.surface,
      ink: ink ?? this.ink,
      muted: muted ?? this.muted,
      primary: primary ?? this.primary,
      primarySubtle: primarySubtle ?? this.primarySubtle,
      accent: accent ?? this.accent,
      accentSubtle: accentSubtle ?? this.accentSubtle,
      track: track ?? this.track,
      borderSubtle: borderSubtle ?? this.borderSubtle,
    );
  }

  @override
  AppThemePalette lerp(ThemeExtension<AppThemePalette>? other, double t) {
    if (other is! AppThemePalette) return this;
    return t < 0.5 ? this : other;
  }
}
