import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../constants.dart';
import '../design_system/theme/theme_palettes.dart';
import '../design_system/tokens/app_metrics.dart';
import '../design_system/tokens/app_typography.dart';

/// Builds the theme for a persisted preset.
///
/// The public API is unchanged: `app.dart` and tests call `fromPreset`. Existing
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
    final secondary = identity.secondaryAccent ?? palette.primaryAccent;
    final onPrimary = _onColor(palette.primaryAccent);

    final colorScheme =
        ColorScheme.fromSeed(
          seedColor: identity.accent,
          brightness: brightness,
        ).copyWith(
          primary: palette.primaryAccent,
          onPrimary: onPrimary,
          secondary: secondary,
          onSecondary: _onColor(secondary),
          primaryContainer: palette.accentSurface,
          onPrimaryContainer: palette.accentForeground,
          secondaryContainer: palette.maintenanceSurface,
          onSecondaryContainer: palette.maintenanceForeground,
          tertiary: palette.analyticsForeground,
          tertiaryContainer: palette.analyticsSurface,
          onTertiaryContainer: palette.analyticsForeground,
          surface: palette.surface,
          surfaceContainerLowest: palette.background,
          surfaceContainerLow: palette.elevatedSurface,
          surfaceContainer: palette.surface,
          surfaceContainerHigh: palette.surface,
          surfaceContainerHighest: palette.accentSurface,
          onSurface: palette.primaryText,
          onSurfaceVariant: palette.secondaryText,
          outline: palette.outline,
          outlineVariant: palette.outline,
          surfaceTint: Colors.transparent,
        );

    final base = ThemeData(
      useMaterial3: true,
      fontFamily: AppTypography.bodyFamily,
      shadowColor: Colors.transparent,
      applyElevationOverlayColor: false,
      splashFactory: NoSplash.splashFactory,
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      hoverColor: Colors.transparent,
      focusColor: Colors.transparent,
      brightness: brightness,
      colorScheme: colorScheme,
      visualDensity: VisualDensity.adaptivePlatformDensity,
      scaffoldBackgroundColor: palette.background,
      extensions: <ThemeExtension<dynamic>>[palette],
    );
    final text = AppTypography.build(base.textTheme);

    return base.copyWith(
      textTheme: text,
      primaryTextTheme: AppTypography.build(base.primaryTextTheme),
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
        titleSpacing: AppSpacing.screenPadding,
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
      iconButtonTheme: IconButtonThemeData(
        style: ButtonStyle(
          overlayColor: const WidgetStatePropertyAll(Colors.transparent),
        ),
      ),
      cardTheme: CardThemeData(
        margin: EdgeInsets.zero,
        elevation: 0,
        shadowColor: Colors.transparent,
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
        contentPadding: AppInsets.control,
        hintStyle: TextStyle(color: palette.tertiaryText),
        border: _inputBorder(palette.outline),
        enabledBorder: _inputBorder(palette.outline),
        focusedBorder: _inputBorder(palette.primaryAccent, width: 1.6),
        errorBorder: _inputBorder(palette.error),
        focusedErrorBorder: _inputBorder(palette.error, width: 1.6),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          elevation: 0,
          shadowColor: Colors.transparent,
          overlayColor: Colors.transparent,
          minimumSize: const Size.fromHeight(AppSpacing.controlHeight),
          padding: AppInsets.control,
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
          overlayColor: Colors.transparent,
          minimumSize: const Size.fromHeight(AppSpacing.controlHeight),
          side: BorderSide(color: palette.outline),
          foregroundColor: palette.primaryAccent,
          padding: AppInsets.control,
          textStyle: text.labelLarge?.copyWith(fontWeight: FontWeight.w700),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.md),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          overlayColor: Colors.transparent,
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
        overlayColor: const WidgetStatePropertyAll(Colors.transparent),
        indicatorColor: palette.accentSurface,
        iconTheme: WidgetStatePropertyAll(
          IconThemeData(color: palette.navigationInactive),
        ),
        labelTextStyle: WidgetStatePropertyAll(
          text.labelSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        elevation: 0,
        modalElevation: 0,
        shadowColor: Colors.transparent,
        backgroundColor: palette.elevatedSurface,
        surfaceTintColor: Colors.transparent,
        modalBackgroundColor: palette.elevatedSurface,
        dragHandleColor: palette.primaryAccent.withValues(alpha: 0.55),
        showDragHandle: true,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadii.hero),
          ),
        ),
      ),
      dialogTheme: DialogThemeData(
        elevation: 0,
        shadowColor: Colors.transparent,
        backgroundColor: palette.elevatedSurface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.xl),
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        menuPadding: AppInsets.menu,
        color: palette.elevatedSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shadowColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.lg),
        ),
        textStyle: text.bodyMedium?.copyWith(
          fontWeight: FontWeight.w600,
          color: palette.primaryText,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        elevation: 0,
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
        elevation: 0,
        pressElevation: 0,
        shadowColor: Colors.transparent,
        selectedShadowColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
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
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        elevation: 0,
        focusElevation: 0,
        hoverElevation: 0,
        highlightElevation: 0,
        disabledElevation: 0,
        backgroundColor: palette.accentSurface,
        foregroundColor: palette.accentForeground,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          elevation: 0,
          shadowColor: Colors.transparent,
          overlayColor: Colors.transparent,
          backgroundColor: palette.accentSurface,
          foregroundColor: palette.accentForeground,
          minimumSize: const Size.fromHeight(AppSpacing.controlHeight),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.md),
          ),
        ).copyWith(elevation: const WidgetStatePropertyAll(0)),
      ),
      datePickerTheme: DatePickerThemeData(
        elevation: 0,
        shadowColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        backgroundColor: palette.elevatedSurface,
        headerBackgroundColor: palette.accentSurface,
        headerForegroundColor: palette.accentForeground,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.xl),
        ),
      ),
      timePickerTheme: TimePickerThemeData(
        elevation: 0,
        backgroundColor: palette.elevatedSurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.xl),
        ),
      ),
      menuTheme: MenuThemeData(
        style: MenuStyle(
          elevation: const WidgetStatePropertyAll(0),
          shadowColor: const WidgetStatePropertyAll(Colors.transparent),
          surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
          backgroundColor: WidgetStatePropertyAll(palette.elevatedSurface),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadii.lg),
            ),
          ),
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          elevation: const WidgetStatePropertyAll(0),
          overlayColor: const WidgetStatePropertyAll(Colors.transparent),
          side: const WidgetStatePropertyAll(BorderSide.none),
          backgroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? palette.accentSurface
                : palette.surface,
          ),
          foregroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? palette.accentForeground
                : palette.secondaryText,
          ),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadii.md),
            ),
          ),
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.md,
            ),
          ),
        ),
      ),
      tooltipTheme: TooltipThemeData(
        padding: AppInsets.control,
        decoration: BoxDecoration(
          color: palette.navigationBackground,
          borderRadius: BorderRadius.circular(AppRadii.sm),
        ),
        textStyle: text.bodySmall?.copyWith(color: palette.navigationActive),
      ),
      sliderTheme: base.sliderTheme.copyWith(
        thumbShape: const RoundSliderThumbShape(
          elevation: 0,
          pressedElevation: 0,
        ),
        rangeThumbShape: const RoundRangeSliderThumbShape(
          elevation: 0,
          pressedElevation: 0,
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

  static Color _onColor(Color background) {
    double contrast(Color foreground) {
      final foregroundLuminance = foreground.computeLuminance();
      final backgroundLuminance = background.computeLuminance();
      final lighter = foregroundLuminance > backgroundLuminance
          ? foregroundLuminance
          : backgroundLuminance;
      final darker = foregroundLuminance > backgroundLuminance
          ? backgroundLuminance
          : foregroundLuminance;
      return (lighter + 0.05) / (darker + 0.05);
    }

    return contrast(Colors.black) >= contrast(Colors.white)
        ? Colors.black
        : Colors.white;
  }
}
