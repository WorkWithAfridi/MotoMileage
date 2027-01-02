import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../constants.dart';
import '../design_system/theme/app_palette.dart';
import '../design_system/theme/theme_palettes.dart';
import '../design_system/tokens/app_metrics.dart';
import '../design_system/tokens/app_typography.dart';

/// Builds the paper-and-ink theme with its single orange signal.
///
/// There is one design in two separately tuned brightnesses. `light()` and
/// `dark()` feed `GetMaterialApp.theme`/`darkTheme`. `fromPreset` remains for
/// callers that still hold a legacy preset: it resolves to that preset's
/// brightness.
class AppTheme {
  static ThemeData light() => forBrightness(Brightness.light);

  static ThemeData dark() => forBrightness(Brightness.dark);

  static ThemeData forBrightness(Brightness brightness) =>
      _build(ThemePalettes.forBrightness(brightness), brightness);

  static ThemeData fromPreset(AppThemePreset preset) =>
      forBrightness(ThemeIdentities.of(preset).brightness);

  static ThemeData fromPresetWithBrightness(
    AppThemePreset preset,
    Brightness brightness,
  ) => forBrightness(brightness);

  static ThemeMode themeModeOf(AppThemeMode mode) => switch (mode) {
    AppThemeMode.system => ThemeMode.system,
    AppThemeMode.light => ThemeMode.light,
    AppThemeMode.dark => ThemeMode.dark,
  };

  /// Ink-tinted interaction overlays: visible but quiet, never coloured.
  static WidgetStateProperty<Color?> _overlay(Color ink) =>
      WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.pressed)) {
          return ink.withValues(alpha: 0.12);
        }
        if (states.contains(WidgetState.focused)) {
          return ink.withValues(alpha: 0.16);
        }
        if (states.contains(WidgetState.hovered)) {
          return ink.withValues(alpha: 0.06);
        }
        return null;
      });

  static ThemeData _build(AppPalette palette, Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final ink = palette.primaryText;
    final onInk = palette.onPrimaryAccent;
    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: palette.primaryAccent,
      onPrimary: onInk,
      primaryContainer: palette.accentSurface,
      onPrimaryContainer: palette.accentForeground,
      secondary: palette.primaryAccent,
      onSecondary: onInk,
      secondaryContainer: palette.surfaceSubtle,
      onSecondaryContainer: palette.primaryText,
      tertiary: palette.secondaryText,
      onTertiary: palette.surface,
      tertiaryContainer: palette.analyticsSurface,
      onTertiaryContainer: palette.analyticsForeground,
      error: palette.error,
      onError: palette.surface,
      errorContainer: palette.surfaceSubtle,
      onErrorContainer: palette.error,
      surface: palette.surface,
      onSurface: palette.primaryText,
      onSurfaceVariant: palette.secondaryText,
      surfaceDim: palette.background,
      surfaceBright: palette.surface,
      surfaceContainerLowest: palette.background,
      surfaceContainerLow: palette.surface,
      surfaceContainer: palette.surface,
      surfaceContainerHigh: palette.surfaceSubtle,
      surfaceContainerHighest: palette.surfaceSubtle,
      outline: palette.borderStrong,
      outlineVariant: palette.outline,
      shadow: Colors.transparent,
      scrim: Colors.black.withValues(alpha: 0.5),
      inverseSurface: palette.primaryAccent,
      onInverseSurface: onInk,
      inversePrimary: palette.surface,
      surfaceTint: Colors.transparent,
    );
    final overlay = _overlay(ink);
    final onInkOverlay = _overlay(onInk);

    final base = ThemeData(
      useMaterial3: true,
      fontFamily: AppTypography.bodyFamily,
      shadowColor: Colors.transparent,
      applyElevationOverlayColor: false,
      splashFactory: NoSplash.splashFactory,
      splashColor: Colors.transparent,
      highlightColor: ink.withValues(alpha: 0.08),
      hoverColor: ink.withValues(alpha: 0.04),
      focusColor: ink.withValues(alpha: 0.16),
      brightness: brightness,
      colorScheme: colorScheme,
      visualDensity: VisualDensity.standard,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      scaffoldBackgroundColor: palette.background,
      canvasColor: palette.background,
      extensions: <ThemeExtension<dynamic>>[palette],
    );
    final text = AppTypography.build(
      base.textTheme,
    ).apply(bodyColor: palette.primaryText, displayColor: palette.primaryText);
    const controlShape = StadiumBorder();
    final buttonText = text.labelLarge;
    WidgetStateProperty<BorderSide?> focusSide(
      BorderSide rest, {
      Color? ring,
    }) => WidgetStateProperty.resolveWith(
      (states) => states.contains(WidgetState.focused)
          ? BorderSide(
              color: ring ?? palette.focus,
              width: AppSpacing.focusOutline,
            )
          : rest,
    );

    return base.copyWith(
      textTheme: text,
      primaryTextTheme: AppTypography.build(base.primaryTextTheme),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.linux: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.windows: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.fuchsia: FadeForwardsPageTransitionsBuilder(),
        },
      ),
      appBarTheme: AppBarTheme(
        titleSpacing: AppSpacing.screenPadding,
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: palette.background,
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
        titleTextStyle: text.titleLarge?.copyWith(color: palette.primaryText),
      ),
      iconTheme: IconThemeData(color: palette.primaryText),
      iconButtonTheme: IconButtonThemeData(
        style: ButtonStyle(
          overlayColor: overlay,
          minimumSize: const WidgetStatePropertyAll(
            Size.square(AppSpacing.minTouchTarget),
          ),
          foregroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.disabled)
                ? palette.textDisabled
                : palette.primaryText,
          ),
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
          borderRadius: BorderRadius.circular(AppRadii.card),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: palette.surface,
        contentPadding: AppInsets.control,
        labelStyle: text.bodyLarge?.copyWith(color: palette.secondaryText),
        floatingLabelStyle: text.bodyMedium?.copyWith(
          color: palette.primaryText,
          fontWeight: FontWeight.w600,
        ),
        hintStyle: text.bodyLarge?.copyWith(color: palette.tertiaryText),
        helperStyle: text.bodySmall?.copyWith(color: palette.secondaryText),
        errorStyle: text.bodySmall?.copyWith(color: palette.error),
        prefixIconColor: palette.secondaryText,
        suffixIconColor: palette.secondaryText,
        border: _inputBorder(palette.borderStrong),
        enabledBorder: _inputBorder(palette.borderStrong),
        disabledBorder: _inputBorder(palette.outline),
        focusedBorder: _inputBorder(
          palette.focus,
          width: AppSpacing.focusOutline,
        ),
        errorBorder: _inputBorder(palette.error),
        focusedErrorBorder: _inputBorder(
          palette.error,
          width: AppSpacing.focusOutline,
        ),
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: palette.primaryText,
        selectionColor: palette.primaryText.withValues(alpha: 0.2),
        selectionHandleColor: palette.primaryText,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style:
            FilledButton.styleFrom(
              elevation: 0,
              shadowColor: Colors.transparent,
              minimumSize: const Size.fromHeight(AppSpacing.controlHeight),
              padding: AppInsets.control,
              backgroundColor: palette.primaryAccent,
              foregroundColor: onInk,
              disabledBackgroundColor: palette.disabled,
              disabledForegroundColor: palette.textDisabled,
              textStyle: buttonText,
              shape: controlShape,
            ).copyWith(
              overlayColor: onInkOverlay,
              // An inset paper ring keeps focus visible on the ink fill.
              side: focusSide(BorderSide.none, ring: onInk),
            ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style:
            OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(AppSpacing.controlHeight),
              foregroundColor: palette.primaryText,
              disabledForegroundColor: palette.tertiaryText,
              padding: AppInsets.control,
              textStyle: buttonText,
              shape: controlShape,
            ).copyWith(
              overlayColor: overlay,
              side: focusSide(BorderSide(color: palette.borderStrong)),
            ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: palette.primaryText,
          minimumSize: const Size(
            AppSpacing.minTouchTarget,
            AppSpacing.minTouchTarget,
          ),
          textStyle: buttonText,
          shape: controlShape,
        ).copyWith(overlayColor: overlay),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style:
            ElevatedButton.styleFrom(
              elevation: 0,
              shadowColor: Colors.transparent,
              backgroundColor: palette.surfaceSubtle,
              foregroundColor: palette.primaryText,
              minimumSize: const Size.fromHeight(AppSpacing.controlHeight),
              textStyle: buttonText,
              shape: controlShape,
            ).copyWith(
              elevation: const WidgetStatePropertyAll(0),
              overlayColor: overlay,
            ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 72,
        elevation: 0,
        backgroundColor: palette.navigationBackground,
        surfaceTintColor: Colors.transparent,
        indicatorColor: palette.navigationActive,
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected)
                ? onInk
                : palette.navigationInactive,
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => text.labelMedium?.copyWith(
            color: states.contains(WidgetState.selected)
                ? palette.primaryText
                : palette.navigationInactive,
          ),
        ),
      ),
      navigationRailTheme: NavigationRailThemeData(
        elevation: 0,
        backgroundColor: palette.navigationBackground,
        indicatorColor: palette.navigationActive,
        selectedIconTheme: IconThemeData(color: onInk),
        unselectedIconTheme: IconThemeData(color: palette.navigationInactive),
        selectedLabelTextStyle: text.labelMedium?.copyWith(
          color: palette.primaryText,
        ),
        unselectedLabelTextStyle: text.labelMedium?.copyWith(
          color: palette.navigationInactive,
        ),
        labelType: NavigationRailLabelType.all,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        elevation: 0,
        modalElevation: 0,
        shadowColor: Colors.transparent,
        backgroundColor: palette.surface,
        surfaceTintColor: Colors.transparent,
        modalBackgroundColor: palette.surface,
        dragHandleColor: palette.borderStrong,
        showDragHandle: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadii.modal),
          ),
        ),
      ),
      dialogTheme: DialogThemeData(
        elevation: 0,
        shadowColor: Colors.transparent,
        backgroundColor: palette.surface,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: text.titleLarge,
        contentTextStyle: text.bodyMedium?.copyWith(
          color: palette.secondaryText,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.modal),
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        menuPadding: AppInsets.menu,
        color: palette.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shadowColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.card),
          side: BorderSide(color: palette.outline),
        ),
        textStyle: text.bodyMedium?.copyWith(
          fontWeight: FontWeight.w500,
          color: palette.primaryText,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        elevation: 0,
        behavior: SnackBarBehavior.floating,
        backgroundColor: palette.primaryAccent,
        actionTextColor: onInk,
        contentTextStyle: text.bodyMedium?.copyWith(color: onInk),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.control),
        ),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: palette.primaryText,
        textColor: palette.primaryText,
        minTileHeight: 56,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.control),
        ),
      ),
      chipTheme: base.chipTheme.copyWith(
        elevation: 0,
        pressElevation: 0,
        shadowColor: Colors.transparent,
        selectedShadowColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        side: BorderSide.none,
        backgroundColor: palette.surfaceSubtle,
        selectedColor: palette.primaryAccent,
        checkmarkColor: onInk,
        labelStyle: text.labelLarge?.copyWith(color: palette.primaryText),
        shape: const StadiumBorder(),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        elevation: 0,
        focusElevation: 0,
        hoverElevation: 0,
        highlightElevation: 0,
        disabledElevation: 0,
        backgroundColor: palette.primaryAccent,
        foregroundColor: onInk,
        extendedTextStyle: buttonText,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.card),
        ),
      ),
      datePickerTheme: DatePickerThemeData(
        elevation: 0,
        shadowColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        backgroundColor: palette.surface,
        headerBackgroundColor: palette.surface,
        headerForegroundColor: palette.primaryText,
        todayBorder: BorderSide(color: palette.signal, width: 2),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.modal),
        ),
      ),
      timePickerTheme: TimePickerThemeData(
        elevation: 0,
        backgroundColor: palette.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.modal),
        ),
      ),
      menuTheme: MenuThemeData(
        style: MenuStyle(
          elevation: const WidgetStatePropertyAll(0),
          shadowColor: const WidgetStatePropertyAll(Colors.transparent),
          surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
          backgroundColor: WidgetStatePropertyAll(palette.surface),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadii.card),
              side: BorderSide(color: palette.outline),
            ),
          ),
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          elevation: const WidgetStatePropertyAll(0),
          overlayColor: overlay,
          minimumSize: const WidgetStatePropertyAll(
            Size(AppSpacing.minTouchTarget, AppSpacing.minTouchTarget),
          ),
          side: WidgetStatePropertyAll(BorderSide(color: palette.outline)),
          backgroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? palette.primaryAccent
                : palette.surface,
          ),
          foregroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? onInk
                : palette.secondaryText,
          ),
          textStyle: WidgetStatePropertyAll(buttonText),
          shape: WidgetStatePropertyAll(controlShape),
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.md,
            ),
          ),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? onInk
              : palette.borderStrong,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? palette.primaryAccent
              : palette.surfaceSubtle,
        ),
        trackOutlineColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? palette.primaryAccent
              : palette.borderStrong,
        ),
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? palette.primaryText
              : palette.borderStrong,
        ),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? palette.primaryAccent
              : Colors.transparent,
        ),
        checkColor: WidgetStatePropertyAll(onInk),
        side: BorderSide(color: palette.borderStrong, width: 1.5),
      ),
      tooltipTheme: TooltipThemeData(
        padding: AppInsets.control,
        decoration: BoxDecoration(
          color: palette.primaryAccent,
          borderRadius: BorderRadius.circular(AppRadii.compact),
        ),
        textStyle: text.bodySmall?.copyWith(color: onInk),
      ),
      sliderTheme: base.sliderTheme.copyWith(
        activeTrackColor: palette.primaryAccent,
        inactiveTrackColor: palette.surfaceSubtle,
        thumbColor: palette.primaryAccent,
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
        linearTrackColor: palette.surfaceSubtle,
        circularTrackColor: palette.surfaceSubtle,
      ),
    );
  }

  static OutlineInputBorder _inputBorder(Color color, {double width = 1}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadii.control),
      borderSide: BorderSide(color: color, width: width),
    );
  }
}
