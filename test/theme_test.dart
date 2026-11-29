import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motomileage/app/constants.dart';
import 'package:motomileage/app/design_system/theme/app_palette.dart';
import 'package:motomileage/app/design_system/theme/theme_palettes.dart';
import 'package:motomileage/app/theme/app_theme.dart';

void main() {
  test('every preset builds a theme carrying the semantic palette', () {
    for (final preset in AppThemePreset.values) {
      final theme = AppTheme.fromPreset(preset);
      final palette = theme.extension<AppPalette>();

      expect(palette, isNotNull, reason: '${preset.name} has no AppPalette');
      expect(
        theme.brightness,
        ThemeIdentities.of(preset).brightness,
        reason: '${preset.name} brightness changed',
      );
      expect(palette!.background, isA<Color>());
      expect(palette.primaryText, isA<Color>());
      expect(palette.heroBackground, isA<Color>());
      expect(palette.fuelSurface, isA<Color>());
      expect(palette.maintenanceSurface, isA<Color>());
      expect(palette.navigationBackground, isA<Color>());
      expect(palette.success, isA<Color>());
      expect(palette.error, isA<Color>());
    }
  });

  test('all 14 preset identifiers remain distinct and complete', () {
    expect(AppThemePreset.values.length, 14);
    final names = AppThemePreset.values.map((e) => e.name).toSet();
    expect(names.length, 14);
    expect(ThemeIdentities.all.length, 14);
    for (final preset in AppThemePreset.values) {
      expect(
        ThemeIdentities.all.any((identity) => identity.preset == preset),
        isTrue,
        reason: '${preset.name} has no identity',
      );
    }
  });

  test('light and dark palettes are available for every preset', () {
    for (final preset in AppThemePreset.values) {
      final light = AppTheme.fromPresetWithBrightness(preset, Brightness.light);
      final dark = AppTheme.fromPresetWithBrightness(preset, Brightness.dark);
      expect(light.brightness, Brightness.light);
      expect(dark.brightness, Brightness.dark);
      expect(light.extension<AppPalette>(), isNotNull);
      expect(dark.extension<AppPalette>(), isNotNull);
    }
  });

  test('lavender haze keeps the approved reference hero tokens', () {
    final palette = ThemePalettes.forPreset(AppThemePreset.lavenderHaze);
    expect(palette.heroBackground, const Color(0xFFF2EDFC));
    expect(palette.heroForeground, const Color(0xFF51338D));
    expect(palette.fuelSurface, const Color(0xFFFFF4D8));
    expect(palette.maintenanceSurface, const Color(0xFFEAF6ED));
    expect(palette.navigationBackground, const Color(0xFF21113F));
  });

  test('status colors keep the same meaning across themes', () {
    for (final preset in AppThemePreset.values) {
      final palette = ThemePalettes.forPreset(preset);
      expect(palette.success, const Color(0xFF2E7D32));
      expect(palette.warning, const Color(0xFFB26A00));
      expect(palette.error, const Color(0xFFC62828));
    }
  });
}
