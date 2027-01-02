import 'package:flutter/material.dart';

import 'studio_palettes.dart';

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
    required this.surfaceSubtle,
    required this.borderStrong,
    required this.focus,
    required this.onPrimaryAccent,
    required this.textDisabled,
    required this.signal,
    required this.signalText,
    required this.costFuel,
    required this.costService,
    required this.costOther,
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

  /// Secondary fill for fields, tracks and icon badges.
  final Color surfaceSubtle;

  /// Field outlines and meaningful non-text boundaries (3:1).
  final Color borderStrong;

  /// Keyboard focus ring.
  final Color focus;

  /// Foreground on [primaryAccent] (ink) fills.
  final Color onPrimaryAccent;

  /// Copy and glyphs on inactive controls only.
  final Color textDisabled;

  /// The one chromatic role: "now" or "needs attention". Draw marks with it
  /// and always put the meaning in words next to it.
  final Color signal;

  /// [signal] dark enough to read, for overdue and expired wording only.
  final Color signalText;

  /// One colour per kind of cost, for chart marks in Insights. Never text.
  final Color costFuel;
  final Color costService;
  final Color costOther;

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
    Color? surfaceSubtle,
    Color? borderStrong,
    Color? focus,
    Color? onPrimaryAccent,
    Color? textDisabled,
    Color? signal,
    Color? signalText,
    Color? costFuel,
    Color? costService,
    Color? costOther,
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
      surfaceSubtle: surfaceSubtle ?? this.surfaceSubtle,
      borderStrong: borderStrong ?? this.borderStrong,
      focus: focus ?? this.focus,
      onPrimaryAccent: onPrimaryAccent ?? this.onPrimaryAccent,
      textDisabled: textDisabled ?? this.textDisabled,
      signal: signal ?? this.signal,
      signalText: signalText ?? this.signalText,
      costFuel: costFuel ?? this.costFuel,
      costService: costService ?? this.costService,
      costOther: costOther ?? this.costOther,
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
      surfaceSubtle: mix(surfaceSubtle, other.surfaceSubtle),
      borderStrong: mix(borderStrong, other.borderStrong),
      focus: mix(focus, other.focus),
      onPrimaryAccent: mix(onPrimaryAccent, other.onPrimaryAccent),
      textDisabled: mix(textDisabled, other.textDisabled),
      signal: mix(signal, other.signal),
      signalText: mix(signalText, other.signalText),
      costFuel: mix(costFuel, other.costFuel),
      costService: mix(costService, other.costService),
      costOther: mix(costOther, other.costOther),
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

/// Fallback used only when a theme was built without the extension (e.g. an
/// isolated widget test that supplies a bare ThemeData): the Studio light
/// palette.
final AppPalette _fallbackPalette = StudioPalettes.light;
