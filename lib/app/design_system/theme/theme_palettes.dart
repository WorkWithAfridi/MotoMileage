import 'package:flutter/material.dart';

import '../../constants.dart';
import 'app_palette.dart';

/// A theme choice shown in the appearance gallery.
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

  bool get isDark => brightness == Brightness.dark;
}

/// The curated presets exposed in Settings. The remaining enum values stay
/// readable so installations with older saved theme IDs keep a valid palette.
abstract final class ThemeIdentities {
  static const List<ThemeIdentity> current = [
    ThemeIdentity(
      preset: AppThemePreset.sunsetSand,
      label: 'Roadbook',
      accent: Color(0xFF9B3F20),
      secondaryAccent: Color(0xFFB4884C),
      brightness: Brightness.light,
    ),
    ThemeIdentity(
      preset: AppThemePreset.arcticBlue,
      label: 'Coastal Run',
      accent: Color(0xFF006978),
      secondaryAccent: Color(0xFFB77B3B),
      brightness: Brightness.light,
    ),
    ThemeIdentity(
      preset: AppThemePreset.forestMist,
      label: 'Trailhead',
      accent: Color(0xFF49652D),
      secondaryAccent: Color(0xFFC08338),
      brightness: Brightness.light,
    ),
    ThemeIdentity(
      preset: AppThemePreset.iconEmberTeal,
      label: 'Workshop',
      accent: Color(0xFFB4451E),
      secondaryAccent: Color(0xFF367C7C),
      brightness: Brightness.light,
    ),
    ThemeIdentity(
      preset: AppThemePreset.roseBlush,
      label: 'Heritage',
      accent: Color(0xFF853741),
      secondaryAccent: Color(0xFFB08A53),
      brightness: Brightness.light,
    ),
    ThemeIdentity(
      preset: AppThemePreset.citrusPop,
      label: 'Track Day',
      accent: Color(0xFFA8192A),
      secondaryAccent: Color(0xFF314C5A),
      brightness: Brightness.light,
    ),
    ThemeIdentity(
      preset: AppThemePreset.volcanicAsh,
      label: 'Pitlane',
      accent: Color(0xFFFF7A32),
      secondaryAccent: Color(0xFFD8E35B),
      brightness: Brightness.dark,
    ),
    ThemeIdentity(
      preset: AppThemePreset.graphiteMono,
      label: 'Night Ride',
      accent: Color(0xFF66C9F4),
      secondaryAccent: Color(0xFFD7B9FF),
      brightness: Brightness.dark,
    ),
  ];

  // Kept for persisted settings and older gallery callers. These IDs are
  // mapped to one of the curated choices by [canonicalPreset].
  static const List<ThemeIdentity> _legacy = [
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
      preset: AppThemePreset.royalIndigo,
      label: 'Royal Indigo',
      accent: Color(0xFF4F46E5),
      brightness: Brightness.dark,
    ),
    ThemeIdentity(
      preset: AppThemePreset.emeraldNight,
      label: 'Emerald Night',
      accent: Color(0xFF059669),
      brightness: Brightness.dark,
    ),
    ThemeIdentity(
      preset: AppThemePreset.lavenderHaze,
      label: 'Lavender Haze',
      accent: Color(0xFF8B5CF6),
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

  static const List<ThemeIdentity> all = [...current, ..._legacy];

  static const Map<AppThemePreset, AppThemePreset> _legacyAliases = {
    AppThemePreset.midnightTeal: AppThemePreset.graphiteMono,
    AppThemePreset.oceanLight: AppThemePreset.arcticBlue,
    AppThemePreset.royalIndigo: AppThemePreset.graphiteMono,
    AppThemePreset.emeraldNight: AppThemePreset.volcanicAsh,
    AppThemePreset.lavenderHaze: AppThemePreset.roseBlush,
    AppThemePreset.iconTealEmber: AppThemePreset.iconEmberTeal,
    AppThemePreset.lavenderBloom: AppThemePreset.sunsetSand,
    AppThemePreset.lavenderNight: AppThemePreset.graphiteMono,
    AppThemePreset.mintDaybreak: AppThemePreset.forestMist,
  };

  static AppThemePreset canonicalPreset(AppThemePreset preset) =>
      _legacyAliases[preset] ?? preset;

  static ThemeIdentity of(AppThemePreset preset) {
    final canonical = canonicalPreset(preset);
    return current.firstWhere((item) => item.preset == canonical);
  }
}

class _ThemeColors {
  const _ThemeColors({
    required this.background,
    required this.surface,
    required this.elevatedSurface,
    required this.primaryText,
    required this.secondaryText,
    required this.tertiaryText,
    required this.outline,
    required this.accentSurface,
    required this.accentForeground,
    required this.heroBackground,
    required this.heroForeground,
    required this.navigationBackground,
    required this.navigationInactive,
  });

  final Color background;
  final Color surface;
  final Color elevatedSurface;
  final Color primaryText;
  final Color secondaryText;
  final Color tertiaryText;
  final Color outline;
  final Color accentSurface;
  final Color accentForeground;
  final Color heroBackground;
  final Color heroForeground;
  final Color navigationBackground;
  final Color navigationInactive;
}

/// Semantic palettes use neutral surfaces and stable feature colors. Each
/// preset owns its surface, accent, hero, and navigation colors rather than
/// tinting every role with a single seed color.
abstract final class ThemePalettes {
  static const _themes = <AppThemePreset, _ThemeColors>{
    AppThemePreset.sunsetSand: _ThemeColors(
      background: Color(0xFFF5F0E6),
      surface: Color(0xFFFBF9F4),
      elevatedSurface: Color(0xFFFFFDF9),
      primaryText: Color(0xFF302720),
      secondaryText: Color(0xFF625850),
      tertiaryText: Color(0xFF756B61),
      outline: Color(0xFFDED4C6),
      accentSurface: Color(0xFFF5DDD2),
      accentForeground: Color(0xFF6B2915),
      heroBackground: Color(0xFFE8C5A2),
      heroForeground: Color(0xFF47250F),
      navigationBackground: Color(0xFF3E2B20),
      navigationInactive: Color(0xFFCFAB8A),
    ),
    AppThemePreset.arcticBlue: _ThemeColors(
      background: Color(0xFFEDF4F6),
      surface: Color(0xFFF7FAFB),
      elevatedSurface: Color(0xFFFFFFFF),
      primaryText: Color(0xFF1C2B31),
      secondaryText: Color(0xFF52636A),
      tertiaryText: Color(0xFF71818A),
      outline: Color(0xFFD1DDE0),
      accentSurface: Color(0xFFD7EDF0),
      accentForeground: Color(0xFF12434B),
      heroBackground: Color(0xFFA5D2D9),
      heroForeground: Color(0xFF143A40),
      navigationBackground: Color(0xFF12343B),
      navigationInactive: Color(0xFF80BBC1),
    ),
    AppThemePreset.forestMist: _ThemeColors(
      background: Color(0xFFF0F3E9),
      surface: Color(0xFFF8FAF4),
      elevatedSurface: Color(0xFFFFFFFF),
      primaryText: Color(0xFF24291F),
      secondaryText: Color(0xFF59604E),
      tertiaryText: Color(0xFF737A68),
      outline: Color(0xFFD7DDCC),
      accentSurface: Color(0xFFE6EDD5),
      accentForeground: Color(0xFF31471F),
      heroBackground: Color(0xFFBDD19A),
      heroForeground: Color(0xFF26371A),
      navigationBackground: Color(0xFF27391F),
      navigationInactive: Color(0xFFA6BA81),
    ),
    AppThemePreset.iconEmberTeal: _ThemeColors(
      background: Color(0xFFF0F0ED),
      surface: Color(0xFFF8F7F3),
      elevatedSurface: Color(0xFFFFFFFF),
      primaryText: Color(0xFF292825),
      secondaryText: Color(0xFF5E5B56),
      tertiaryText: Color(0xFF77736D),
      outline: Color(0xFFD7D4CD),
      accentSurface: Color(0xFFFCE2D6),
      accentForeground: Color(0xFF762E15),
      heroBackground: Color(0xFFF0B89A),
      heroForeground: Color(0xFF4A2113),
      navigationBackground: Color(0xFF3A2720),
      navigationInactive: Color(0xFFD39070),
    ),
    AppThemePreset.roseBlush: _ThemeColors(
      background: Color(0xFFF5EFEB),
      surface: Color(0xFFFAF7F5),
      elevatedSurface: Color(0xFFFFFEFC),
      primaryText: Color(0xFF2D2021),
      secondaryText: Color(0xFF655355),
      tertiaryText: Color(0xFF7B6869),
      outline: Color(0xFFE0D2D0),
      accentSurface: Color(0xFFF4DFE1),
      accentForeground: Color(0xFF5F232D),
      heroBackground: Color(0xFFD9B8A9),
      heroForeground: Color(0xFF3F2320),
      navigationBackground: Color(0xFF42282C),
      navigationInactive: Color(0xFFD7ACAA),
    ),
    AppThemePreset.citrusPop: _ThemeColors(
      background: Color(0xFFF2F4F6),
      surface: Color(0xFFF8F9FA),
      elevatedSurface: Color(0xFFFFFFFF),
      primaryText: Color(0xFF20262B),
      secondaryText: Color(0xFF59646D),
      tertiaryText: Color(0xFF737F87),
      outline: Color(0xFFD6DBDF),
      accentSurface: Color(0xFFF7DCE0),
      accentForeground: Color(0xFF6B1220),
      heroBackground: Color(0xFFE6E9EC),
      heroForeground: Color(0xFF242A2E),
      navigationBackground: Color(0xFF20262B),
      navigationInactive: Color(0xFFAFBAC2),
    ),
    AppThemePreset.volcanicAsh: _ThemeColors(
      background: Color(0xFF15191B),
      surface: Color(0xFF202729),
      elevatedSurface: Color(0xFF293235),
      primaryText: Color(0xFFF3F5F2),
      secondaryText: Color(0xFFB4C0BC),
      tertiaryText: Color(0xFF87938F),
      outline: Color(0xFF405050),
      accentSurface: Color(0xFF50301E),
      accentForeground: Color(0xFFFFD4BE),
      heroBackground: Color(0xFFF67836),
      heroForeground: Color(0xFF261006),
      navigationBackground: Color(0xFF0B1111),
      navigationInactive: Color(0xFFA6B6B0),
    ),
    AppThemePreset.graphiteMono: _ThemeColors(
      background: Color(0xFF111823),
      surface: Color(0xFF1B2533),
      elevatedSurface: Color(0xFF243244),
      primaryText: Color(0xFFF2F6FB),
      secondaryText: Color(0xFFB3C0CE),
      tertiaryText: Color(0xFF8594A4),
      outline: Color(0xFF3B4B60),
      accentSurface: Color(0xFF17465B),
      accentForeground: Color(0xFFC7EEFF),
      heroBackground: Color(0xFF125070),
      heroForeground: Color(0xFFD8F5FF),
      navigationBackground: Color(0xFF0A111A),
      navigationInactive: Color(0xFF9ABFD2),
    ),
  };

  // Feature colors remain stable so fuel, maintenance, analytics, and expense
  // cards communicate the same meaning in every appearance.
  static const _fuelLight = Color(0xFFFFF1C2);
  static const _fuelLightText = Color(0xFF644500);
  static const _maintenanceLight = Color(0xFFE1F2E3);
  static const _maintenanceLightText = Color(0xFF285337);
  static const _analyticsLight = Color(0xFFE3F1FA);
  static const _analyticsLightText = Color(0xFF244E67);
  static const _expenseLight = Color(0xFFFBE3E0);
  static const _expenseLightText = Color(0xFF7A2D27);
  static const _warningLight = Color(0xFFFCEBCC);
  static const _warningLightText = Color(0xFF6B4600);

  static const _fuelDark = Color(0xFF4A3512);
  static const _fuelDarkText = Color(0xFFFFE08A);
  static const _maintenanceDark = Color(0xFF173A2A);
  static const _maintenanceDarkText = Color(0xFFA6E1B7);
  static const _analyticsDark = Color(0xFF16354A);
  static const _analyticsDarkText = Color(0xFFB7E2F8);
  static const _expenseDark = Color(0xFF482626);
  static const _expenseDarkText = Color(0xFFFFB5A9);
  static const _warningDark = Color(0xFF4B3216);
  static const _warningDarkText = Color(0xFFFFD988);

  static AppPalette forPreset(AppThemePreset preset, {Brightness? brightness}) {
    if (preset == AppThemePreset.lavenderHaze) {
      return _legacyLavenderHaze();
    }
    if (preset == AppThemePreset.lavenderBloom ||
        preset == AppThemePreset.lavenderNight) {
      final isDark =
          brightness == Brightness.dark ||
          (brightness == null && preset == AppThemePreset.lavenderNight);
      return _legacyLavender(isDark: isDark);
    }

    final identity = ThemeIdentities.of(preset);
    final resolvedBrightness = brightness ?? identity.brightness;
    final colors = _themes[identity.preset]!;
    if (resolvedBrightness == identity.brightness) {
      return _fromColors(colors, identity);
    }
    return _alternateBrightness(identity, resolvedBrightness);
  }

  static AppPalette _fromColors(_ThemeColors colors, ThemeIdentity identity) {
    final isDark = identity.isDark;
    return AppPalette(
      background: colors.background,
      surface: colors.surface,
      elevatedSurface: colors.elevatedSurface,
      primaryText: colors.primaryText,
      secondaryText: colors.secondaryText,
      tertiaryText: colors.tertiaryText,
      outline: colors.outline,
      primaryAccent: identity.accent,
      accentSurface: colors.accentSurface,
      accentForeground: colors.accentForeground,
      heroBackground: colors.heroBackground,
      heroForeground: colors.heroForeground,
      fuelSurface: isDark ? _fuelDark : _fuelLight,
      fuelForeground: isDark ? _fuelDarkText : _fuelLightText,
      maintenanceSurface: isDark ? _maintenanceDark : _maintenanceLight,
      maintenanceForeground: isDark
          ? _maintenanceDarkText
          : _maintenanceLightText,
      analyticsSurface: isDark ? _analyticsDark : _analyticsLight,
      analyticsForeground: isDark ? _analyticsDarkText : _analyticsLightText,
      expenseSurface: isDark ? _expenseDark : _expenseLight,
      expenseForeground: isDark ? _expenseDarkText : _expenseLightText,
      navigationBackground: colors.navigationBackground,
      navigationInactive: colors.navigationInactive,
      navigationActive: isDark ? const Color(0xFFF7F8F4) : Colors.white,
      success: isDark ? const Color(0xFF9BD5A2) : const Color(0xFF26723A),
      warningSurface: isDark ? _warningDark : _warningLight,
      warningForeground: isDark ? _warningDarkText : _warningLightText,
      warning: isDark ? _warningDarkText : const Color(0xFF9A5B00),
      error: isDark ? const Color(0xFFFFB4AB) : const Color(0xFFB3261E),
      disabled: isDark ? const Color(0xFF696D70) : const Color(0xFFB8B5AE),
    );
  }

  static AppPalette _alternateBrightness(
    ThemeIdentity identity,
    Brightness brightness,
  ) {
    final isDark = brightness == Brightness.dark;
    final accent = identity.accent;
    final background = isDark
        ? _blend(const Color(0xFF111820), accent, 0.055)
        : const Color(0xFFF6F7F7);
    final surface = isDark
        ? _blend(const Color(0xFF1B252E), accent, 0.08)
        : const Color(0xFFFBFCFC);
    final elevated = isDark ? _blend(surface, accent, 0.1) : Colors.white;
    final primaryText = isDark
        ? const Color(0xFFF3F5F6)
        : const Color(0xFF20272A);
    final secondaryText = isDark
        ? const Color(0xFFB7C0C5)
        : const Color(0xFF596267);
    final primaryAccent = isDark
        ? _lighten(accent, 0.32)
        : _darken(accent, 0.12);
    final accentSurface = isDark
        ? _blend(surface, primaryAccent, 0.3)
        : _blend(Colors.white, primaryAccent, 0.14);
    final accentForeground = isDark
        ? _lighten(primaryAccent, 0.58)
        : _darken(primaryAccent, 0.45);
    final nav = isDark ? const Color(0xFF0B1116) : const Color(0xFF263238);
    return AppPalette(
      background: background,
      surface: surface,
      elevatedSurface: elevated,
      primaryText: primaryText,
      secondaryText: secondaryText,
      tertiaryText: isDark ? const Color(0xFF89949A) : const Color(0xFF748086),
      outline: isDark ? const Color(0xFF3C4850) : const Color(0xFFD7DEE1),
      primaryAccent: primaryAccent,
      accentSurface: accentSurface,
      accentForeground: accentForeground,
      heroBackground: accentSurface,
      heroForeground: accentForeground,
      fuelSurface: isDark ? _fuelDark : _fuelLight,
      fuelForeground: isDark ? _fuelDarkText : _fuelLightText,
      maintenanceSurface: isDark ? _maintenanceDark : _maintenanceLight,
      maintenanceForeground: isDark
          ? _maintenanceDarkText
          : _maintenanceLightText,
      analyticsSurface: isDark ? _analyticsDark : _analyticsLight,
      analyticsForeground: isDark ? _analyticsDarkText : _analyticsLightText,
      expenseSurface: isDark ? _expenseDark : _expenseLight,
      expenseForeground: isDark ? _expenseDarkText : _expenseLightText,
      navigationBackground: nav,
      navigationInactive: isDark
          ? const Color(0xFFA5B1B8)
          : const Color(0xFFB9C3C7),
      navigationActive: Colors.white,
      success: isDark ? const Color(0xFF9BD5A2) : const Color(0xFF26723A),
      warningSurface: isDark ? _warningDark : _warningLight,
      warningForeground: isDark ? _warningDarkText : _warningLightText,
      warning: isDark ? _warningDarkText : const Color(0xFF9A5B00),
      error: isDark ? const Color(0xFFFFB4AB) : const Color(0xFFB3261E),
      disabled: isDark ? const Color(0xFF696D70) : const Color(0xFFB8B5AE),
    );
  }

  // These two saved IDs had published reference colors. Keep direct palette
  // reads compatible while AppTheme maps their saved settings to current
  // choices through ThemeIdentities.canonicalPreset.
  static AppPalette _legacyLavenderHaze() =>
      _legacyLavender(isDark: false).copyWith(
        heroBackground: const Color(0xFFB99AF5),
        heroForeground: const Color(0xFF52358B),
        fuelSurface: const Color(0xFFFFF4D8),
        maintenanceSurface: const Color(0xFFEAF6ED),
        navigationBackground: const Color(0xFF21113F),
      );

  static AppPalette _legacyLavender({required bool isDark}) => AppPalette(
    background: isDark ? const Color(0xFF130B23) : Colors.white,
    surface: isDark ? const Color(0xFF241637) : const Color(0xFFF6F5F8),
    elevatedSurface: isDark ? const Color(0xFF302044) : Colors.white,
    primaryText: isDark ? const Color(0xFFF1EBFC) : const Color(0xFF19093D),
    secondaryText: isDark ? const Color(0xFFB9AEC9) : const Color(0xFF77727F),
    tertiaryText: isDark ? const Color(0xFF9B8EAD) : const Color(0xFF9A95A2),
    outline: isDark ? const Color(0xFF51465E) : const Color(0xFFE6E3EC),
    primaryAccent: isDark ? const Color(0xFFB99AF5) : const Color(0xFF7953BD),
    accentSurface: isDark ? const Color(0xFF40285F) : const Color(0xFFF1EBFC),
    accentForeground: isDark
        ? const Color(0xFFDFCDFF)
        : const Color(0xFF52358B),
    heroBackground: isDark ? const Color(0xFFB99AF5) : const Color(0xFFB99AF5),
    heroForeground: isDark ? const Color(0xFF19093D) : const Color(0xFF19093D),
    fuelSurface: isDark ? const Color(0xFF463719) : const Color(0xFFF9CF65),
    fuelForeground: isDark ? const Color(0xFFF9CF65) : const Color(0xFF624400),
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
    expenseSurface: isDark ? const Color(0xFF48263E) : const Color(0xFFF5C5DF),
    expenseForeground: isDark
        ? const Color(0xFFF5C5DF)
        : const Color(0xFF743457),
    navigationBackground: const Color(0xFF19093D),
    navigationInactive: const Color(0xFFB99AF5),
    navigationActive: Colors.white,
    success: isDark ? const Color(0xFFA5D6A7) : const Color(0xFF2E7D32),
    warningSurface: isDark ? const Color(0xFF493021) : const Color(0xFFF8D5B0),
    warningForeground: isDark
        ? const Color(0xFFF8D5B0)
        : const Color(0xFF784315),
    warning: isDark ? const Color(0xFFFFCC80) : const Color(0xFFB26A00),
    error: isDark ? const Color(0xFFFFB4AB) : const Color(0xFFC62828),
    disabled: const Color(0xFFBDB8C6),
  );

  static Color _blend(Color a, Color b, double amount) =>
      Color.lerp(a, b, amount) ?? a;

  static Color _lighten(Color color, double amount) =>
      _blend(color, Colors.white, amount);

  static Color _darken(Color color, double amount) =>
      _blend(color, Colors.black, amount);
}
