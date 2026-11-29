import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../constants.dart';
import '../design_system/theme/theme_palettes.dart';
import '../design_system/tokens/app_metrics.dart';
import '../design_system/tokens/app_typography.dart';

/// Builds the theme for a persisted preset.
///
/// The public API is unchanged: `app.dart` and tests call `fromPreset`. All 14
/// preset identifiers remain valid. Geometry, typography, spacing, motion and
/// interaction patterns are shared; only the palette changes per preset.
class AppTheme {
  static ThemeData fromPreset(AppThemePreset preset) {
    final identity = ThemeIdentities.of(preset);
    return _build(identity, identity.brightness);
  }

  /// Exposed for the theme gallery and theme-matrix tests so a light palette can
  /// be previewed on a dark preset (and vice versa) without changing the saved
  /// preset.
  static ThemeData fromPresetWithBrightness(
    AppThemePreset preset,
    Brightness brightness,
  ) {
    return _build(ThemeIdentities.of(preset), brightness);
  }

  static ThemeData _build(ThemeIdentity identity, Brightness brightness) {
    final palette = ThemePalettes.forPreset(
      identity.preset,
      brightness: brightness,
    );
    final isDark = brightness == Brightness.dark;
    final onAccent = identity.accent.computeLuminance() > 0.42
        ? Colors.black
        : Colors.white;
    final onPrimary = isDark ? Colors.black : onAccent;

    final colorScheme =
        ColorScheme.fromSeed(
          seedColor: identity.accent,
          brightness: brightness,
        ).copyWith(
          primary: palette.primaryAccent,
          onPrimary: onPrimary,
          secondary: identity.secondaryAccent ?? palette.primaryAccent,
          surface: palette.surface,
          onSurface: palette.primaryText,
          onSurfaceVariant: palette.secondaryText,
          outline: palette.outline,
          outlineVariant: palette.outline,
          surfaceTint: Colors.transparent,
        );

    final base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      visualDensity: VisualDensity.adaptivePlatformDensity,
      scaffoldBackgroundColor: palette.background,
      extensions: <ThemeExtension<dynamic>>[palette],
    );
    final text = AppTypography.build(base.textTheme);

    return base.copyWith(
      textTheme: text,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.linux: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.windows: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.fuchsia: FadeUpwardsPageTransitionsBuilder(),
        },
      ),
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        foregroundColor: palette.primaryText,
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
          statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
          systemNavigationBarColor: palette.navigationBackground,
          systemNavigationBarIconBrightness: isDark
              ? Brightness.light
              : Brightness.dark,
        ),
        titleTextStyle: text.titleLarge?.copyWith(
          fontWeight: FontWeight.w800,
          color: palette.primaryText,
        ),
      ),
      iconTheme: IconThemeData(color: palette.primaryText),
      cardTheme: CardThemeData(
        elevation: 0,
        shadowColor: Colors.black.withValues(alpha: isDark ? 0.22 : 0.06),
        surfaceTintColor: Colors.transparent,
        color: palette.surface,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.lg),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: palette.elevatedSurface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        hintStyle: TextStyle(color: palette.tertiaryText),
        border: _inputBorder(palette.outline),
        enabledBorder: _inputBorder(palette.outline),
        focusedBorder: _inputBorder(palette.primaryAccent, width: 1.6),
        errorBorder: _inputBorder(palette.error),
        focusedErrorBorder: _inputBorder(palette.error, width: 1.6),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(48),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          backgroundColor: palette.primaryAccent,
          foregroundColor: onPrimary,
          disabledBackgroundColor: palette.disabled,
          textStyle: text.labelLarge?.copyWith(fontWeight: FontWeight.w700),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.md),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(48),
          side: BorderSide(color: palette.outline),
          foregroundColor: palette.primaryAccent,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          textStyle: text.labelLarge?.copyWith(fontWeight: FontWeight.w700),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.md),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: palette.primaryAccent,
          textStyle: text.labelLarge?.copyWith(fontWeight: FontWeight.w700),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.sm),
          ),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 72,
        elevation: 0,
        backgroundColor: palette.navigationBackground,
        surfaceTintColor: Colors.transparent,
        indicatorColor: palette.accentSurface,
        iconTheme: WidgetStatePropertyAll(
          IconThemeData(color: palette.navigationInactive),
        ),
        labelTextStyle: WidgetStatePropertyAll(
          text.labelSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: palette.surface,
        surfaceTintColor: Colors.transparent,
        modalBackgroundColor: palette.surface,
        showDragHandle: true,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadii.xl),
          ),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: palette.elevatedSurface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.xl),
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: palette.elevatedSurface,
        surfaceTintColor: Colors.transparent,
        elevation: isDark ? 6 : 10,
        shadowColor: Colors.black.withValues(alpha: isDark ? 0.35 : 0.16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
        ),
        menuPadding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        textStyle: text.bodyMedium?.copyWith(
          fontWeight: FontWeight.w600,
          color: palette.primaryText,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: palette.elevatedSurface,
        contentTextStyle: text.bodyMedium?.copyWith(color: palette.primaryText),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
        ),
      ),
      listTileTheme: ListTileThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
        ),
      ),
      chipTheme: base.chipTheme.copyWith(
        side: BorderSide.none,
        backgroundColor: palette.accentSurface,
        labelStyle: text.bodySmall?.copyWith(
          color: palette.accentForeground,
          fontWeight: FontWeight.w700,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.sm),
        ),
      ),
      dividerTheme: DividerThemeData(color: palette.outline, space: 1),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: palette.primaryAccent,
        linearTrackColor: palette.accentSurface,
        circularTrackColor: palette.accentSurface,
      ),
    );
  }

  static OutlineInputBorder _inputBorder(Color color, {double width = 1}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadii.md),
      borderSide: BorderSide(color: color, width: width),
    );
  }
}
