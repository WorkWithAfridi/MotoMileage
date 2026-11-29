import 'package:flutter/material.dart';

import '../../constants.dart';
import 'app_palette.dart';

/// Compact identity of a theme preset, used to build both the full palette and
/// the miniature previews in the theme gallery.
@immutable
class ThemeIdentity {
  const ThemeIdentity({
    required this.preset,
    required this.label,
    required this.accent,
    required this.brightness,
    this.secondaryAccent,
  });

  final AppThemePreset preset;
  final String label;
  final Color accent;
  final Brightness brightness;
  final Color? secondaryAccent;

  bool get isDualAccent => secondaryAccent != null;
  bool get isDark => brightness == Brightness.dark;
}

/// Per-preset identities. Values mirror the original seeds and labels so every
/// existing user selection stays valid and recognizable.
abstract final class ThemeIdentities {
  static const List<ThemeIdentity> all = [
    ThemeIdentity(
      preset: AppThemePreset.midnightTeal,
      label: 'Midnight Teal',
      accent: Color(0xFF0A7E8C),
      brightness: Brightness.dark,
    ),
    ThemeIdentity(
      preset: AppThemePreset.oceanLight,
      label: 'Ocean Light',
      accent: Color(0xFF0A7E8C),
      brightness: Brightness.light,
    ),
    ThemeIdentity(
      preset: AppThemePreset.forestMist,
      label: 'Forest Mist',
      accent: Color(0xFF2D6A4F),
      brightness: Brightness.light,
    ),
    ThemeIdentity(
      preset: AppThemePreset.sunsetSand,
      label: 'Sunset Sand',
      accent: Color(0xFFB85C38),
      brightness: Brightness.light,
    ),
    ThemeIdentity(
      preset: AppThemePreset.royalIndigo,
      label: 'Royal Indigo',
      accent: Color(0xFF4F46E5),
      brightness: Brightness.dark,
    ),
    ThemeIdentity(
      preset: AppThemePreset.roseBlush,
      label: 'Rose Blush',
      accent: Color(0xFFDB2777),
      brightness: Brightness.light,
    ),
    ThemeIdentity(
      preset: AppThemePreset.volcanicAsh,
      label: 'Volcanic Ash',
      accent: Color(0xFF7C2D12),
      brightness: Brightness.dark,
    ),
    ThemeIdentity(
      preset: AppThemePreset.arcticBlue,
      label: 'Arctic Blue',
      accent: Color(0xFF0EA5E9),
      brightness: Brightness.light,
    ),
    ThemeIdentity(
      preset: AppThemePreset.emeraldNight,
      label: 'Emerald Night',
      accent: Color(0xFF059669),
      brightness: Brightness.dark,
    ),
    ThemeIdentity(
      preset: AppThemePreset.citrusPop,
      label: 'Citrus Pop',
      accent: Color(0xFFCA8A04),
      brightness: Brightness.light,
    ),
    ThemeIdentity(
      preset: AppThemePreset.lavenderHaze,
      label: 'Lavender Haze',
      accent: Color(0xFF8B5CF6),
      brightness: Brightness.light,
    ),
    ThemeIdentity(
      preset: AppThemePreset.graphiteMono,
      label: 'Graphite Mono',
      accent: Color(0xFF525252),
      brightness: Brightness.dark,
    ),
    ThemeIdentity(
      preset: AppThemePreset.iconEmberTeal,
      label: 'Ember & Teal',
      accent: Color(0xFFED4C00),
      secondaryAccent: Color(0xFF14789A),
      brightness: Brightness.light,
    ),
    ThemeIdentity(
      preset: AppThemePreset.iconTealEmber,
      label: 'Teal & Ember',
      accent: Color(0xFF14789A),
      secondaryAccent: Color(0xFFED4C00),
      brightness: Brightness.light,
    ),
    ThemeIdentity(
      preset: AppThemePreset.lavenderBloom,
      label: 'Lavender Bloom',
      accent: Color(0xFF7953BD),
      secondaryAccent: Color(0xFF52358B),
      brightness: Brightness.light,
    ),
    ThemeIdentity(
      preset: AppThemePreset.lavenderNight,
      label: 'Lavender Night',
      accent: Color(0xFFB99AF5),
      secondaryAccent: Color(0xFFBFE3CC),
      brightness: Brightness.dark,
    ),
    ThemeIdentity(
      preset: AppThemePreset.mintDaybreak,
      label: 'Mint Daybreak',
      accent: Color(0xFF276749),
      secondaryAccent: Color(0xFF7953BD),
      brightness: Brightness.light,
    ),
  ];

  static ThemeIdentity of(AppThemePreset preset) =>
      all.firstWhere((item) => item.preset == preset, orElse: () => all.first);
}

/// Builds the full semantic palette for a preset.
///
/// The light default palette follows the approved reference tokens. Every other
/// preset keeps the same roles but tints them with its own accent, so all
/// themes share one layout/geometry while retaining their identity.
abstract final class ThemePalettes {
  // Approved reference baseline.
  static const _white = Color(0xFFFFFFFF);
  static const _secondarySurface = Color(0xFFF6F5F8);
  static const _primaryText = Color(0xFF211D28);
  static const _secondaryText = Color(0xFF77727F);
  static const _tertiaryText = Color(0xFF9A95A2);
  static const _outline = Color(0xFFE6E3EC);

  static const _lavenderSurface = Color(0xFFF2EDFC);
  static const _lavenderForeground = Color(0xFF51338D);
  static const _lavenderHero = Color(0xFFB99AF5);
  static const _lavenderHeroForeground = Color(0xFF52358B);
  static const _yellowSurface = Color(0xFFFFF4D8);
  static const _yellowForeground = Color(0xFF78520B);
  static const _greenSurface = Color(0xFFEAF6ED);
  static const _greenForeground = Color(0xFF39744F);
  static const _blueSurface = Color(0xFFEAF6FD);
  static const _blueForeground = Color(0xFF246E9B);
  static const _navDark = Color(0xFF21113F);
  static const _navDarkInactive = Color(0xFF39265C);

  static const _success = Color(0xFF2E7D32);
  static const _warning = Color(0xFFB26A00);
  static const _error = Color(0xFFC62828);
  static const _disabled = Color(0xFFBDB8C6);

  static AppPalette forPreset(AppThemePreset preset, {Brightness? brightness}) {
    final identity = ThemeIdentities.of(preset);
    final resolvedBrightness = brightness ?? identity.brightness;
    final palette = _build(identity, resolvedBrightness);
    final isDark = resolvedBrightness == Brightness.dark;
    if (preset == AppThemePreset.lavenderBloom ||
        preset == AppThemePreset.lavenderNight) {
      // Exact reference swatches in light mode; deeper surfaces and pastel
      // foregrounds preserve the same feature identities in dark mode.
      return palette.copyWith(
        background: isDark ? const Color(0xFF130B23) : _white,
        surface: isDark ? const Color(0xFF241637) : _secondarySurface,
        elevatedSurface: isDark ? const Color(0xFF302044) : _white,
        primaryText: isDark ? const Color(0xFFF1EBFC) : const Color(0xFF19093D),
        primaryAccent: isDark
            ? const Color(0xFFB99AF5)
            : const Color(0xFF7953BD),
        accentSurface: isDark
            ? const Color(0xFF40285F)
            : const Color(0xFFF1EBFC),
        accentForeground: isDark
            ? const Color(0xFFDFCDFF)
            : const Color(0xFF52358B),
        heroBackground: const Color(0xFFB99AF5),
        heroForeground: const Color(0xFF19093D),
        fuelSurface: isDark ? const Color(0xFF463719) : const Color(0xFFF9CF65),
        fuelForeground: isDark
            ? const Color(0xFFF9CF65)
            : const Color(0xFF624400),
        maintenanceSurface: isDark
            ? const Color(0xFF203C30)
            : const Color(0xFFBFE3CC),
        maintenanceForeground: isDark
            ? const Color(0xFFBFE3CC)
            : const Color(0xFF245239),
        analyticsSurface: isDark
            ? const Color(0xFF1D3648)
            : const Color(0xFFBCE4F9),
        analyticsForeground: isDark
            ? const Color(0xFFBCE4F9)
            : const Color(0xFF23516D),
        expenseSurface: isDark
            ? const Color(0xFF48263E)
            : const Color(0xFFF5C5DF),
        expenseForeground: isDark
            ? const Color(0xFFF5C5DF)
            : const Color(0xFF743457),
        warningSurface: isDark
            ? const Color(0xFF493021)
            : const Color(0xFFF8D5B0),
        warningForeground: isDark
            ? const Color(0xFFF8D5B0)
            : const Color(0xFF784315),
        navigationBackground: const Color(0xFF19093D),
        navigationInactive: const Color(0xFFB99AF5),
        navigationActive: _white,
      );
    }
    if (preset == AppThemePreset.mintDaybreak && isDark) {
      return palette.copyWith(
        warningSurface: const Color(0xFF493021),
        warningForeground: const Color(0xFFF8D5B0),
      );
    }
    if (preset == AppThemePreset.mintDaybreak && !isDark) {
      return palette.copyWith(
        background: const Color(0xFFFAFDFB),
        accentSurface: const Color(0xFFE6F4EB),
        heroBackground: const Color(0xFFBFE3CC),
        heroForeground: const Color(0xFF245239),
        expenseSurface: const Color(0xFFF5C5DF),
        expenseForeground: const Color(0xFF743457),
        navigationBackground: const Color(0xFF15382B),
        navigationInactive: const Color(0xFFBFE3CC),
      );
    }
    return palette;
  }

  static AppPalette _build(ThemeIdentity identity, Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final accent = identity.accent;
    final harmonize = isDark ? 0.22 : 0.12;

    // Dark surfaces stay deep and subtly tinted rather than pure black.
    final background = isDark
        ? _blend(const Color(0xFF12141A), accent, 0.08)
        : _blend(_white, accent, 0.02);
    final surface = isDark
        ? _blend(const Color(0xFF1D2129), accent, 0.12)
        : _blend(_secondarySurface, accent, 0.05);
    final elevatedSurface = isDark ? _blend(surface, accent, 0.14) : _white;

    final primaryText = isDark ? const Color(0xFFF4F2F7) : _primaryText;
    final secondaryText = isDark ? const Color(0xFFABA6B3) : _secondaryText;
    final tertiaryText = isDark ? const Color(0xFF7F7A88) : _tertiaryText;
    final outline = isDark ? const Color(0xFF3A3542) : _outline;

    final primaryAccent = isDark ? _lighten(accent, 0.42) : accent;
    final accentSurface = isDark
        ? _blend(surface, accent, 0.3)
        : _blend(_white, accent, 0.14);
    final accentForeground = isDark
        ? _lighten(accent, 0.6)
        : _darken(accent, 0.42);

    // The lavender preset uses the approved reference tokens verbatim.
    final isLavender = identity.preset == AppThemePreset.lavenderHaze;
    final heroBackground = isDark
        ? _blend(surface, accent, 0.38)
        : isLavender
        ? _lavenderHero
        : _blend(_lavenderSurface, accent, 0.2);
    final heroForeground = isDark
        ? _lighten(accent, 0.68)
        : isLavender
        ? _lavenderHeroForeground
        : _blend(_lavenderForeground, accent, 0.35);

    final fuelSurface = isDark
        ? _blend(surface, const Color(0xFFF9CF65), 0.26)
        : isLavender
        ? _yellowSurface
        : _blend(_yellowSurface, accent, harmonize * 0.5);
    final fuelForeground = isDark
        ? const Color(0xFFFFD97A)
        : isLavender
        ? _yellowForeground
        : _blend(_yellowForeground, accent, harmonize * 0.35);

    final maintenanceSurface = isDark
        ? _blend(surface, const Color(0xFFBFE3CC), 0.24)
        : isLavender
        ? _greenSurface
        : _blend(_greenSurface, accent, harmonize * 0.5);
    final maintenanceForeground = isDark
        ? const Color(0xFFB7E8C8)
        : isLavender
        ? _greenForeground
        : _blend(_greenForeground, accent, harmonize * 0.35);

    final analyticsSurface = isDark
        ? _blend(surface, const Color(0xFFBCE4F9), 0.24)
        : isLavender
        ? _blueSurface
        : _blend(_blueSurface, accent, harmonize * 0.5);
    final analyticsForeground = isDark
        ? const Color(0xFFBEE6FA)
        : isLavender
        ? _blueForeground
        : _blend(_blueForeground, accent, harmonize * 0.35);

    final expenseSurface = isDark
        ? _blend(surface, const Color(0xFFF9CF65), 0.24)
        : isLavender
        ? _yellowSurface
        : _blend(_yellowSurface, accent, harmonize * 0.6);
    final expenseForeground = isDark
        ? const Color(0xFFFFD97A)
        : isLavender
        ? _yellowForeground
        : _blend(_yellowForeground, accent, harmonize * 0.4);

    final navigationBackground = isDark
        ? _blend(const Color(0xFF0E0A1A), accent, 0.2)
        : isLavender
        ? _navDark
        : _blend(_navDark, accent, 0.12);
    final navigationInactive = isDark
        ? _lighten(_navDarkInactive, 0.22)
        : isLavender
        ? _navDarkInactive
        : _blend(_navDarkInactive, accent, 0.1);
    final navigationActive = isDark ? _lighten(accent, 0.82) : _white;

    return AppPalette(
      background: background,
      surface: surface,
      elevatedSurface: elevatedSurface,
      primaryText: primaryText,
      secondaryText: secondaryText,
      tertiaryText: tertiaryText,
      outline: outline,
      primaryAccent: primaryAccent,
      accentSurface: accentSurface,
      accentForeground: accentForeground,
      heroBackground: heroBackground,
      heroForeground: heroForeground,
      fuelSurface: fuelSurface,
      fuelForeground: fuelForeground,
      maintenanceSurface: maintenanceSurface,
      maintenanceForeground: maintenanceForeground,
      analyticsSurface: analyticsSurface,
      analyticsForeground: analyticsForeground,
      expenseSurface: expenseSurface,
      expenseForeground: expenseForeground,
      navigationBackground: navigationBackground,
      navigationInactive: navigationInactive,
      navigationActive: navigationActive,
      success: isDark ? const Color(0xFFA5D6A7) : _success,
      warning: isDark ? const Color(0xFFFFCC80) : _warning,
      warningSurface: Color.alphaBlend(
        _error.withValues(alpha: 0.12),
        elevatedSurface,
      ),
      warningForeground: isDark ? const Color(0xFFFFB4AB) : _error,
      error: isDark ? const Color(0xFFFFB4AB) : _error,
      disabled: _disabled,
    );
  }

  static Color _blend(Color a, Color b, double t) =>
      Color.lerp(a, b, t.clamp(0.0, 1.0)) ?? a;

  static Color _lighten(Color color, double amount) =>
      _blend(color, Colors.white, amount);

  static Color _darken(Color color, double amount) =>
      _blend(color, Colors.black, amount);
}
