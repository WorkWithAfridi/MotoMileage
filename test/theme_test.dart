import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motomileage/app/constants.dart';
import 'package:motomileage/app/design_system/theme/app_palette.dart';
import 'package:motomileage/app/design_system/theme/studio_palettes.dart';
import 'package:motomileage/app/design_system/theme/theme_palettes.dart';
import 'package:motomileage/app/design_system/tokens/generated/studio_tokens.dart';
import 'package:motomileage/app/models/app_settings.dart';
import 'package:motomileage/app/theme/app_theme.dart';

double _contrast(Color a, Color b) {
  final x = a.computeLuminance();
  final y = b.computeLuminance();
  return x > y ? (x + 0.05) / (y + 0.05) : (y + 0.05) / (x + 0.05);
}

/// Warm greys drift a little between channels; an accent does not.
bool _isMuted(Color color) {
  final r = (color.r * 255).round();
  final g = (color.g * 255).round();
  final b = (color.b * 255).round();
  final spread =
      [r, g, b].reduce((a, c) => a > c ? a : c) -
      [r, g, b].reduce((a, c) => a < c ? a : c);
  return spread <= 20;
}

List<Color> _roles(AppPalette p) => [
  p.background,
  p.surface,
  p.elevatedSurface,
  p.surfaceSubtle,
  p.primaryText,
  p.secondaryText,
  p.tertiaryText,
  p.outline,
  p.borderStrong,
  p.primaryAccent,
  p.onPrimaryAccent,
  p.accentSurface,
  p.accentForeground,
  p.heroBackground,
  p.heroForeground,
  p.fuelSurface,
  p.fuelForeground,
  p.maintenanceSurface,
  p.maintenanceForeground,
  p.analyticsSurface,
  p.analyticsForeground,
  p.expenseSurface,
  p.expenseForeground,
  p.navigationBackground,
  p.navigationInactive,
  p.navigationActive,
  p.success,
  p.warningSurface,
  p.warningForeground,
  p.warning,
  p.disabled,
  p.focus,
  p.error,
  p.textDisabled,
];

void main() {
  test('light and dark themes carry the Studio palette', () {
    for (final brightness in Brightness.values) {
      final theme = AppTheme.forBrightness(brightness);
      expect(theme.brightness, brightness);
      expect(theme.extension<AppPalette>(), StudioPalettes.of(brightness));
      expect(
        theme.scaffoldBackgroundColor,
        StudioPalettes.of(brightness).background,
      );
    }
    expect(StudioPalettes.light.background, StudioPalette.light.canvas);
    expect(StudioPalettes.dark.background, StudioPalette.dark.canvas);
  });

  test('orange is the only status colour; cost colours stay apart', () {
    for (final palette in [StudioPalettes.light, StudioPalettes.dark]) {
      for (final color in _roles(palette)) {
        expect(_isMuted(color), isTrue, reason: '$color is a second accent');
      }
      expect(_isMuted(palette.signal), isFalse);
      for (final surface in [
        palette.background,
        palette.surface,
        palette.elevatedSurface,
      ]) {
        expect(
          _contrast(surface, palette.signalText),
          greaterThanOrEqualTo(4.5),
        );
        for (final mark in [
          palette.costFuel,
          palette.costService,
          palette.costOther,
        ]) {
          expect(_contrast(surface, mark), greaterThanOrEqualTo(3));
        }
      }
      // Dots and rings on paper are meaningful shapes: 3:1.
      expect(
        _contrast(palette.background, palette.signal),
        greaterThanOrEqualTo(3),
      );
    }
  });

  test('primary controls are ink and text pairs pass WCAG AA', () {
    for (final brightness in Brightness.values) {
      final theme = AppTheme.forBrightness(brightness);
      final p = theme.extension<AppPalette>()!;
      expect(theme.colorScheme.primary, p.primaryText);
      for (final pair in [
        (p.background, p.primaryText),
        (p.surface, p.primaryText),
        (p.surface, p.secondaryText),
        (p.background, p.secondaryText),
        (p.surfaceSubtle, p.tertiaryText),
        (p.heroBackground, p.heroForeground),
        (p.primaryAccent, p.onPrimaryAccent),
        (p.surface, p.error),
        (p.navigationBackground, p.navigationInactive),
      ]) {
        expect(
          _contrast(pair.$1, pair.$2),
          greaterThanOrEqualTo(4.5),
          reason: '$brightness: $pair',
        );
      }
      // Meaningful non-text boundaries (field outlines) need 3:1.
      expect(
        _contrast(p.surface, p.borderStrong),
        greaterThanOrEqualTo(3),
        reason: '$brightness field outline',
      );
    }
  });

  test('all themes keep surfaces flat in every state', () {
    for (final brightness in Brightness.values) {
      final theme = AppTheme.forBrightness(brightness);
      expect(theme.shadowColor, Colors.transparent);
      expect(theme.cardTheme.elevation, 0);
      expect(theme.cardTheme.shadowColor, Colors.transparent);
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
    }
  });

  test('keyboard focus is visible on controls', () {
    for (final brightness in Brightness.values) {
      final theme = AppTheme.forBrightness(brightness);
      expect(theme.focusColor.a, greaterThan(0));
      final focused = {WidgetState.focused};
      expect(
        theme.filledButtonTheme.style!.overlayColor!.resolve(focused),
        isNotNull,
      );
      expect(theme.outlinedButtonTheme.style!.side!.resolve(focused)!.width, 2);
      final focusedBorder =
          theme.inputDecorationTheme.focusedBorder! as OutlineInputBorder;
      expect(focusedBorder.borderSide.width, 2);
    }
  });

  test('legacy presets resolve to their original brightness', () {
    for (final preset in AppThemePreset.values) {
      final theme = AppTheme.fromPreset(preset);
      expect(theme.brightness, ThemeIdentities.of(preset).brightness);
    }
    expect(ThemeIdentities.of(AppThemePreset.volcanicAsh).isDark, isTrue);
    expect(ThemeIdentities.of(AppThemePreset.arcticBlue).isDark, isFalse);
  });

  test('theme mode round trips and migrates from legacy presets', () {
    for (final mode in AppThemeMode.values) {
      final settings = AppSettings.defaults.copyWith(themeMode: mode);
      expect(settings.toMap()['themeMode'], mode.name);
      expect(AppSettings.fromMap(settings.toMap()).themeMode, mode);
    }
    // Fresh installs follow the system.
    expect(AppSettings.defaults.themeMode, AppThemeMode.system);
    expect(AppSettings.fromMap({}).themeMode, AppThemeMode.system);
    // Settings from before the redesign keep their brightness.
    expect(
      AppSettings.fromMap({'themePreset': 'volcanicAsh'}).themeMode,
      AppThemeMode.dark,
    );
    expect(
      AppSettings.fromMap({'themePreset': 'sunsetSand'}).themeMode,
      AppThemeMode.light,
    );
    expect(
      AppSettings.fromMap({'darkMode': true}).themeMode,
      AppThemeMode.dark,
    );
    expect(
      AppSettings.fromMap({'themeMode': 'future'}).themeMode,
      AppThemeMode.system,
    );
    // Unknown presets still parse.
    expect(
      AppSettings.fromMap({'themePreset': 'futureTheme'}).themePreset,
      AppSettings.defaults.themePreset,
    );
  });

  test('AppThemeMode maps to the Material ThemeMode', () {
    expect(AppTheme.themeModeOf(AppThemeMode.system), ThemeMode.system);
    expect(AppTheme.themeModeOf(AppThemeMode.light), ThemeMode.light);
    expect(AppTheme.themeModeOf(AppThemeMode.dark), ThemeMode.dark);
  });

  test('generated Dart tokens match docs/design/tokens.json', () {
    final json =
        jsonDecode(File('docs/design/tokens.json').readAsStringSync())
            as Map<String, dynamic>;
    expect(json['palette'], 'paper-signal');
    final themes = json['themes'] as Map<String, dynamic>;
    Color parse(String hex) {
      final digits = hex.substring(1);
      return digits.length == 8
          ? Color(
              int.parse(
                digits.substring(6) + digits.substring(0, 6),
                radix: 16,
              ),
            )
          : Color(int.parse('FF$digits', radix: 16));
    }

    for (final (name, roles) in [
      ('light', StudioPalette.light),
      ('dark', StudioPalette.dark),
    ]) {
      final tokens = themes[name] as Map<String, dynamic>;
      final expected = {
        'canvas': roles.canvas,
        'surface': roles.surface,
        'surfaceRaised': roles.surfaceRaised,
        'surfaceSubtle': roles.surfaceSubtle,
        'surfaceStrong': roles.surfaceStrong,
        'text': roles.text,
        'textSecondary': roles.textSecondary,
        'textMuted': roles.textMuted,
        'textDisabled': roles.textDisabled,
        'borderSubtle': roles.borderSubtle,
        'borderStrong': roles.borderStrong,
        'primary': roles.primary,
        'onPrimary': roles.onPrimary,
        'focus': roles.focus,
        'signal': roles.signal,
        'signalText': roles.signalText,
        'costFuel': roles.costFuel,
        'costService': roles.costService,
        'costOther': roles.costOther,
        'negativeText': roles.negativeText,
        'warningText': roles.warningText,
        'positiveText': roles.positiveText,
      };
      expected.forEach((key, color) {
        expect(color, parse(tokens[key] as String), reason: '$name.$key');
      });
    }
  });

  test('palette roles copy and interpolate during theme transitions', () {
    final light = StudioPalettes.light;
    final dark = StudioPalettes.dark;
    expect(light.copyWith(focus: dark.focus).focus, dark.focus);
    expect(light.lerp(dark, 1).surfaceSubtle, dark.surfaceSubtle);
    expect(light.lerp(dark, 0).borderStrong, light.borderStrong);
  });
}
