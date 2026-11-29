import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motomileage/app/constants.dart';
import 'package:motomileage/app/design_system/theme/app_palette.dart';
import 'package:motomileage/app/design_system/theme/theme_palettes.dart';
import 'package:motomileage/app/theme/app_theme.dart';
import 'package:motomileage/app/models/app_settings.dart';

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
      expect(theme.cardTheme.elevation, 0, reason: '${preset.name} cards');
      expect(
        theme.cardTheme.shadowColor,
        Colors.transparent,
        reason: '${preset.name} card shadow',
      );
    }
  });

  test('all themes keep controls and overlays flat in every state', () {
    for (final preset in AppThemePreset.values) {
      final theme = AppTheme.fromPreset(preset);
      final palette = theme.extension<AppPalette>()!;
      expect(theme.shadowColor, Colors.transparent);
      expect(theme.appBarTheme.elevation, 0);
      expect(theme.appBarTheme.scrolledUnderElevation, 0);
      expect(theme.dialogTheme.elevation, 0);
      expect(theme.bottomSheetTheme.elevation, 0);
      expect(theme.bottomSheetTheme.modalElevation, 0);
      expect(theme.popupMenuTheme.elevation, 0);
      expect(theme.snackBarTheme.elevation, 0);
      expect(theme.datePickerTheme.elevation, 0);
      expect(theme.timePickerTheme.elevation, 0);
      expect(theme.chipTheme.elevation, 0);
      expect(theme.chipTheme.pressElevation, 0);
      final fab = theme.floatingActionButtonTheme;
      expect([
        fab.elevation,
        fab.focusElevation,
        fab.hoverElevation,
        fab.highlightElevation,
        fab.disabledElevation,
      ], everyElement(0));
      for (final states in [
        <WidgetState>{},
        {WidgetState.pressed},
        {WidgetState.focused},
        {WidgetState.hovered},
        {WidgetState.disabled},
      ]) {
        expect(theme.elevatedButtonTheme.style!.elevation!.resolve(states), 0);
        expect(theme.menuTheme.style!.elevation!.resolve(states), 0);
        expect(theme.segmentedButtonTheme.style!.elevation!.resolve(states), 0);
      }
      expect(theme.colorScheme.primaryContainer, palette.accentSurface);
      expect(theme.colorScheme.onPrimaryContainer, palette.accentForeground);
      expect(theme.colorScheme.tertiaryContainer, palette.analyticsSurface);
    }
  });

  test('all preset identifiers remain distinct and complete', () {
    expect(AppThemePreset.values.length, 17);
    final names = AppThemePreset.values.map((e) => e.name).toSet();
    expect(names.length, 17);
    expect(ThemeIdentities.all.length, 17);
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
    expect(palette.heroBackground, const Color(0xFFB99AF5));
    expect(palette.heroForeground, const Color(0xFF52358B));
    expect(palette.fuelSurface, const Color(0xFFFFF4D8));
    expect(palette.maintenanceSurface, const Color(0xFFEAF6ED));
    expect(palette.navigationBackground, const Color(0xFF21113F));
  });

  test('lavender bloom uses the supplied feature palette', () {
    final palette = ThemePalettes.forPreset(AppThemePreset.lavenderBloom);
    expect(palette.primaryAccent, const Color(0xFF7953BD));
    expect(palette.accentSurface, const Color(0xFFF1EBFC));
    expect(palette.accentForeground, const Color(0xFF52358B));
    expect(palette.heroBackground, const Color(0xFFB99AF5));
    expect(palette.heroForeground, const Color(0xFF19093D));
    expect(palette.navigationBackground, const Color(0xFF19093D));
    expect(palette.fuelSurface, const Color(0xFFF9CF65));
    expect(palette.maintenanceSurface, const Color(0xFFBFE3CC));
    expect(palette.analyticsSurface, const Color(0xFFBCE4F9));
    expect(palette.expenseSurface, const Color(0xFFF5C5DF));
    expect(palette.warningSurface, const Color(0xFFF8D5B0));
  });

  test('new theme foregrounds remain readable in both brightness modes', () {
    double contrast(Color a, Color b) {
      final x = a.computeLuminance();
      final y = b.computeLuminance();
      return x > y ? (x + 0.05) / (y + 0.05) : (y + 0.05) / (x + 0.05);
    }

    for (final preset in [
      AppThemePreset.lavenderBloom,
      AppThemePreset.lavenderNight,
      AppThemePreset.mintDaybreak,
    ]) {
      for (final brightness in Brightness.values) {
        final theme = AppTheme.fromPresetWithBrightness(preset, brightness);
        final p = theme.extension<AppPalette>()!;
        for (final pair in [
          (p.background, p.primaryText),
          (p.heroBackground, p.heroForeground),
          (p.accentSurface, p.accentForeground),
          (p.fuelSurface, p.fuelForeground),
          (p.maintenanceSurface, p.maintenanceForeground),
          (p.analyticsSurface, p.analyticsForeground),
          (p.expenseSurface, p.expenseForeground),
          (p.warningSurface, p.warningForeground),
          (p.navigationBackground, p.navigationActive),
          (theme.colorScheme.primary, theme.colorScheme.onPrimary),
        ]) {
          expect(
            contrast(pair.$1, pair.$2),
            greaterThanOrEqualTo(4.5),
            reason: '${preset.name} $brightness: $pair',
          );
        }
      }
    }
  });

  test('every saved theme round trips and unknown themes use the default', () {
    for (final preset in AppThemePreset.values) {
      final settings = AppSettings.defaults.copyWith(themePreset: preset);
      expect(settings.toMap()['themePreset'], preset.name);
      expect(AppSettings.fromMap(settings.toMap()).themePreset, preset);
    }
    expect(
      AppSettings.fromMap({'themePreset': 'futureTheme'}).themePreset,
      AppSettings.defaults.themePreset,
    );
    expect(
      AppSettings.fromMap({}).themePreset,
      AppSettings.defaults.themePreset,
    );
  });

  test('warning roles copy and interpolate during theme transitions', () {
    final bloom = ThemePalettes.forPreset(AppThemePreset.lavenderBloom);
    final night = ThemePalettes.forPreset(AppThemePreset.lavenderNight);
    expect(bloom.copyWith().warningSurface, bloom.warningSurface);
    expect(bloom.copyWith().warningForeground, bloom.warningForeground);
    final middle = bloom.lerp(night, 0.5);
    expect(
      middle.warningSurface,
      Color.lerp(bloom.warningSurface, night.warningSurface, 0.5),
    );
    expect(
      middle.warningForeground,
      Color.lerp(bloom.warningForeground, night.warningForeground, 0.5),
    );
  });

  test('status colors keep the same meaning across themes', () {
    for (final preset in AppThemePreset.values) {
      final palette = ThemePalettes.forPreset(preset);
      final isDark = ThemeIdentities.of(preset).isDark;
      expect(
        palette.success,
        isDark ? const Color(0xFFA5D6A7) : const Color(0xFF2E7D32),
      );
      expect(
        palette.warning,
        isDark ? const Color(0xFFFFCC80) : const Color(0xFFB26A00),
      );
      expect(
        palette.error,
        isDark ? const Color(0xFFFFB4AB) : const Color(0xFFC62828),
      );
    }
  });
}
