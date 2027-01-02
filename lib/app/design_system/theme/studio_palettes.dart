import 'package:flutter/material.dart';

import '../tokens/generated/studio_tokens.dart';
import 'app_palette.dart';

/// Maps the generated paper-and-ink roles onto the app's semantic roles.
///
/// Warm neutrals carry everything. Feature roles (fuel, maintenance, analytics,
/// expense, warning) resolve to the neutral subtle surface with ink text:
/// meaning comes from labels and hierarchy. `signal` is the one status colour;
/// the cost colours belong to the Insights charts.
///
/// Source of truth: `docs/design/tokens.json` →
/// `tokens/generated/studio_tokens.dart` (regenerate, don't edit).
abstract final class StudioPalettes {
  static final AppPalette light = AppPalette(
    background: StudioPalette.light.canvas,
    surface: StudioPalette.light.surface,
    elevatedSurface: StudioPalette.light.surfaceRaised,
    surfaceSubtle: StudioPalette.light.surfaceSubtle,
    primaryText: StudioPalette.light.text,
    secondaryText: StudioPalette.light.textSecondary,
    tertiaryText: StudioPalette.light.textMuted,
    textDisabled: StudioPalette.light.textDisabled,
    outline: StudioPalette.light.borderSubtle,
    borderStrong: StudioPalette.light.borderStrong,
    primaryAccent: StudioPalette.light.primary,
    onPrimaryAccent: StudioPalette.light.onPrimary,
    accentSurface: StudioPalette.light.surfaceSubtle,
    accentForeground: StudioPalette.light.text,
    heroBackground: StudioPalette.light.primary,
    heroForeground: StudioPalette.light.onPrimary,
    fuelSurface: StudioPalette.light.surfaceSubtle,
    fuelForeground: StudioPalette.light.text,
    maintenanceSurface: StudioPalette.light.surfaceSubtle,
    maintenanceForeground: StudioPalette.light.text,
    analyticsSurface: StudioPalette.light.surfaceSubtle,
    analyticsForeground: StudioPalette.light.text,
    expenseSurface: StudioPalette.light.surfaceSubtle,
    expenseForeground: StudioPalette.light.text,
    navigationBackground: StudioPalette.light.canvas,
    navigationInactive: StudioPalette.light.textSecondary,
    navigationActive: StudioPalette.light.primary,
    success: StudioPalette.light.positiveText,
    warningSurface: StudioPalette.light.surfaceSubtle,
    warningForeground: StudioPalette.light.warningText,
    warning: StudioPalette.light.warningText,
    error: StudioPalette.light.negativeText,
    disabled: StudioPalette.light.surfaceStrong,
    focus: StudioPalette.light.focus,
    signal: StudioPalette.light.signal,
    signalText: StudioPalette.light.signalText,
    costFuel: StudioPalette.light.costFuel,
    costService: StudioPalette.light.costService,
    costOther: StudioPalette.light.costOther,
  );

  static final AppPalette dark = AppPalette(
    background: StudioPalette.dark.canvas,
    surface: StudioPalette.dark.surface,
    elevatedSurface: StudioPalette.dark.surfaceRaised,
    surfaceSubtle: StudioPalette.dark.surfaceSubtle,
    primaryText: StudioPalette.dark.text,
    secondaryText: StudioPalette.dark.textSecondary,
    tertiaryText: StudioPalette.dark.textMuted,
    textDisabled: StudioPalette.dark.textDisabled,
    outline: StudioPalette.dark.borderSubtle,
    borderStrong: StudioPalette.dark.borderStrong,
    primaryAccent: StudioPalette.dark.primary,
    onPrimaryAccent: StudioPalette.dark.onPrimary,
    accentSurface: StudioPalette.dark.surfaceSubtle,
    accentForeground: StudioPalette.dark.text,
    heroBackground: StudioPalette.dark.primary,
    heroForeground: StudioPalette.dark.onPrimary,
    fuelSurface: StudioPalette.dark.surfaceSubtle,
    fuelForeground: StudioPalette.dark.text,
    maintenanceSurface: StudioPalette.dark.surfaceSubtle,
    maintenanceForeground: StudioPalette.dark.text,
    analyticsSurface: StudioPalette.dark.surfaceSubtle,
    analyticsForeground: StudioPalette.dark.text,
    expenseSurface: StudioPalette.dark.surfaceSubtle,
    expenseForeground: StudioPalette.dark.text,
    navigationBackground: StudioPalette.dark.canvas,
    navigationInactive: StudioPalette.dark.textSecondary,
    navigationActive: StudioPalette.dark.primary,
    success: StudioPalette.dark.positiveText,
    warningSurface: StudioPalette.dark.surfaceSubtle,
    warningForeground: StudioPalette.dark.warningText,
    warning: StudioPalette.dark.warningText,
    error: StudioPalette.dark.negativeText,
    disabled: StudioPalette.dark.surfaceStrong,
    focus: StudioPalette.dark.focus,
    signal: StudioPalette.dark.signal,
    signalText: StudioPalette.dark.signalText,
    costFuel: StudioPalette.dark.costFuel,
    costService: StudioPalette.dark.costService,
    costOther: StudioPalette.dark.costOther,
  );

  static AppPalette of(Brightness brightness) =>
      brightness == Brightness.dark ? dark : light;
}
