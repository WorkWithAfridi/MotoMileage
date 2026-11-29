import 'package:flutter/material.dart';

/// Semantic color roles shared by every theme in the redesign.
///
/// Feature widgets read colors from this extension rather than from
/// `ColorScheme` directly, so every preset can express its own identity while
/// keeping identical information hierarchy and component behavior.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.background,
    required this.surface,
    required this.elevatedSurface,
    required this.primaryText,
    required this.secondaryText,
    required this.tertiaryText,
    required this.outline,
    required this.primaryAccent,
    required this.accentSurface,
    required this.accentForeground,
    required this.heroBackground,
    required this.heroForeground,
    required this.fuelSurface,
    required this.fuelForeground,
    required this.maintenanceSurface,
    required this.maintenanceForeground,
    required this.analyticsSurface,
    required this.analyticsForeground,
    required this.expenseSurface,
    required this.expenseForeground,
    required this.navigationBackground,
    required this.navigationInactive,
    required this.navigationActive,
    required this.success,
    required this.warningSurface,
    required this.warningForeground,
    required this.warning,
    required this.error,
    required this.disabled,
  });

  final Color background;
  final Color surface;
  final Color elevatedSurface;
  final Color primaryText;
  final Color secondaryText;
  final Color tertiaryText;
  final Color outline;
  final Color primaryAccent;
  final Color accentSurface;
  final Color accentForeground;
  final Color heroBackground;
  final Color heroForeground;
  final Color fuelSurface;
  final Color fuelForeground;
  final Color maintenanceSurface;
  final Color maintenanceForeground;
  final Color analyticsSurface;
  final Color analyticsForeground;
  final Color expenseSurface;
  final Color expenseForeground;
  final Color navigationBackground;
  final Color navigationInactive;
  final Color navigationActive;
  final Color success;
  final Color warningSurface;
  final Color warningForeground;
  final Color warning;
  final Color error;
  final Color disabled;

  @override
  AppPalette copyWith({
    Color? background,
    Color? surface,
    Color? elevatedSurface,
    Color? primaryText,
    Color? secondaryText,
    Color? tertiaryText,
    Color? outline,
    Color? primaryAccent,
    Color? accentSurface,
    Color? accentForeground,
    Color? heroBackground,
    Color? heroForeground,
    Color? fuelSurface,
    Color? fuelForeground,
    Color? maintenanceSurface,
    Color? maintenanceForeground,
    Color? analyticsSurface,
    Color? analyticsForeground,
    Color? expenseSurface,
    Color? expenseForeground,
    Color? navigationBackground,
    Color? navigationInactive,
    Color? navigationActive,
    Color? success,
    Color? warningSurface,
    Color? warningForeground,
    Color? warning,
    Color? error,
    Color? disabled,
  }) {
    return AppPalette(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      elevatedSurface: elevatedSurface ?? this.elevatedSurface,
      primaryText: primaryText ?? this.primaryText,
      secondaryText: secondaryText ?? this.secondaryText,
      tertiaryText: tertiaryText ?? this.tertiaryText,
      outline: outline ?? this.outline,
      primaryAccent: primaryAccent ?? this.primaryAccent,
      accentSurface: accentSurface ?? this.accentSurface,
      accentForeground: accentForeground ?? this.accentForeground,
      heroBackground: heroBackground ?? this.heroBackground,
      heroForeground: heroForeground ?? this.heroForeground,
      fuelSurface: fuelSurface ?? this.fuelSurface,
      fuelForeground: fuelForeground ?? this.fuelForeground,
      maintenanceSurface: maintenanceSurface ?? this.maintenanceSurface,
      maintenanceForeground:
          maintenanceForeground ?? this.maintenanceForeground,
      analyticsSurface: analyticsSurface ?? this.analyticsSurface,
      analyticsForeground: analyticsForeground ?? this.analyticsForeground,
      expenseSurface: expenseSurface ?? this.expenseSurface,
      expenseForeground: expenseForeground ?? this.expenseForeground,
      navigationBackground: navigationBackground ?? this.navigationBackground,
      navigationInactive: navigationInactive ?? this.navigationInactive,
      navigationActive: navigationActive ?? this.navigationActive,
      success: success ?? this.success,
      warningSurface: warningSurface ?? this.warningSurface,
      warningForeground: warningForeground ?? this.warningForeground,
      warning: warning ?? this.warning,
      error: error ?? this.error,
      disabled: disabled ?? this.disabled,
    );
  }

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t) ?? a;
    return AppPalette(
      background: mix(background, other.background),
      surface: mix(surface, other.surface),
      elevatedSurface: mix(elevatedSurface, other.elevatedSurface),
      primaryText: mix(primaryText, other.primaryText),
      secondaryText: mix(secondaryText, other.secondaryText),
      tertiaryText: mix(tertiaryText, other.tertiaryText),
      outline: mix(outline, other.outline),
      primaryAccent: mix(primaryAccent, other.primaryAccent),
      accentSurface: mix(accentSurface, other.accentSurface),
      accentForeground: mix(accentForeground, other.accentForeground),
      heroBackground: mix(heroBackground, other.heroBackground),
      heroForeground: mix(heroForeground, other.heroForeground),
      fuelSurface: mix(fuelSurface, other.fuelSurface),
      fuelForeground: mix(fuelForeground, other.fuelForeground),
      maintenanceSurface: mix(maintenanceSurface, other.maintenanceSurface),
      maintenanceForeground: mix(
        maintenanceForeground,
        other.maintenanceForeground,
      ),
      analyticsSurface: mix(analyticsSurface, other.analyticsSurface),
      analyticsForeground: mix(analyticsForeground, other.analyticsForeground),
      expenseSurface: mix(expenseSurface, other.expenseSurface),
      expenseForeground: mix(expenseForeground, other.expenseForeground),
      navigationBackground: mix(
        navigationBackground,
        other.navigationBackground,
      ),
      navigationInactive: mix(navigationInactive, other.navigationInactive),
      navigationActive: mix(navigationActive, other.navigationActive),
      success: mix(success, other.success),
      warningSurface: mix(warningSurface, other.warningSurface),
      warningForeground: mix(warningForeground, other.warningForeground),
      warning: mix(warning, other.warning),
      error: mix(error, other.error),
      disabled: mix(disabled, other.disabled),
    );
  }
}

/// Convenience accessor for the active semantic palette.
AppPalette appPaletteOf(BuildContext context) {
  final palette = Theme.of(context).extension<AppPalette>();
  assert(
    palette != null,
    'AppPalette is missing. Ensure AppTheme builds the theme with the extension.',
  );
  return palette ?? _fallbackPalette;
}

/// A neutral fallback used only when a theme was built without the extension
/// (e.g. an isolated widget test that supplies a bare ThemeData).
const AppPalette _fallbackPalette = AppPalette(
  background: Color(0xFFFFFFFF),
  surface: Color(0xFFF6F5F8),
  elevatedSurface: Color(0xFFFFFFFF),
  primaryText: Color(0xFF211D28),
  secondaryText: Color(0xFF77727F),
  tertiaryText: Color(0xFF9A95A2),
  outline: Color(0xFFE6E3EC),
  primaryAccent: Color(0xFF8B5CF6),
  accentSurface: Color(0xFFF2EDFC),
  accentForeground: Color(0xFF51338D),
  heroBackground: Color(0xFFF2EDFC),
  heroForeground: Color(0xFF51338D),
  fuelSurface: Color(0xFFFFF4D8),
  fuelForeground: Color(0xFF78520B),
  maintenanceSurface: Color(0xFFEAF6ED),
  maintenanceForeground: Color(0xFF39744F),
  analyticsSurface: Color(0xFFEAF6FD),
  analyticsForeground: Color(0xFF246E9B),
  expenseSurface: Color(0xFFFFF4D8),
  expenseForeground: Color(0xFF78520B),
  navigationBackground: Color(0xFF21113F),
  navigationInactive: Color(0xFF39265C),
  navigationActive: Color(0xFFFFFFFF),
  success: Color(0xFF2E7D32),
  warning: Color(0xFFB26A00),
  warningSurface: Color(0xFFF9E5E5),
  warningForeground: Color(0xFFC62828),
  error: Color(0xFFC62828),
  disabled: Color(0xFFBDB8C6),
);
