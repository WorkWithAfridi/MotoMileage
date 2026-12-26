import 'package:flutter/material.dart';

import '../../constants.dart';
import 'app_palette.dart';
import 'studio_palettes.dart';

/// A legacy colour preset from releases before the Studio redesign.
///
/// Presets are no longer user-selectable. They stay readable so stored
/// settings and old backups keep resolving to the brightness the rider chose
/// (see `AppSettings.fromMap`).
@immutable
class ThemeIdentity {
  const ThemeIdentity({required this.preset, required this.brightness});

  final AppThemePreset preset;
  final Brightness brightness;

  bool get isDark => brightness == Brightness.dark;
}

abstract final class ThemeIdentities {
  static const _darkPresets = {
    AppThemePreset.midnightTeal,
    AppThemePreset.royalIndigo,
    AppThemePreset.volcanicAsh,
    AppThemePreset.emeraldNight,
    AppThemePreset.graphiteMono,
    AppThemePreset.lavenderNight,
  };

  static List<ThemeIdentity> get all => [
    for (final preset in AppThemePreset.values) of(preset),
  ];

  static ThemeIdentity of(AppThemePreset preset) => ThemeIdentity(
    preset: preset,
    brightness: _darkPresets.contains(preset)
        ? Brightness.dark
        : Brightness.light,
  );
}

/// Every preset resolves to the monochrome Studio palette for a brightness.
abstract final class ThemePalettes {
  static AppPalette forBrightness(Brightness brightness) =>
      StudioPalettes.of(brightness);

  static AppPalette forPreset(
    AppThemePreset preset, {
    Brightness? brightness,
  }) => StudioPalettes.of(brightness ?? ThemeIdentities.of(preset).brightness);
}
