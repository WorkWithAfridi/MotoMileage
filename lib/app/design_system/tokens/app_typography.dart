import 'package:flutter/material.dart';

/// Afridi Studio typography, bundled so the hierarchy is identical offline.
///
/// Manrope: display, headings and the hero metric (600–800).
/// Inter: body, labels, controls, tables and figures (400–600, 700 emphasis),
/// with tabular lining numerals so changing readings keep their width.
/// Unsupported scripts (Chinese, Hindi, Bengali) continue through Flutter's
/// platform font fallback.
///
/// Studio scale → Material roles (size/line height):
/// display 48/56 → displayLarge · mobile display 32/40 → displaySmall ·
/// h1 36/44 → headlineLarge · h2 28/36 → headlineMedium · h3 22/30 →
/// headlineSmall · title 18/26 → titleLarge · body 16/24 → bodyLarge ·
/// secondary 14/20 → bodyMedium · label 12/16 → bodySmall/labelMedium.
abstract final class AppTypography {
  static const bodyFamily = 'Inter';
  static const headingFamily = 'Manrope';
  static const List<FontFeature> _tabular = [FontFeature.tabularFigures()];

  static double _h(double size, double line) => line / size;

  /// Inter tabular figures for metric cards and comparable data.
  static TextStyle? metric(TextStyle? base) => base?.copyWith(
    fontFamily: bodyFamily,
    fontFeatures: _tabular,
    letterSpacing: -0.2,
    fontWeight: FontWeight.w700,
  );

  /// Manrope tabular figures for the single hero reading on a screen.
  static TextStyle? heroMetric(TextStyle? base) => base?.copyWith(
    fontFamily: headingFamily,
    fontFeatures: _tabular,
    fontWeight: FontWeight.w700,
  );

  /// Preserve the active ColorScheme's semantic text colors.
  static TextTheme build(TextTheme base) {
    final text = base.apply(fontFamily: bodyFamily);
    TextStyle? heading(
      TextStyle? style,
      double size,
      double line,
      FontWeight weight,
      double tracking,
    ) => style?.copyWith(
      fontFamily: headingFamily,
      fontSize: size,
      height: _h(size, line),
      fontWeight: weight,
      letterSpacing: tracking,
      fontFeatures: _tabular,
    );
    TextStyle? body(
      TextStyle? style,
      double size,
      double line,
      FontWeight weight, {
      double tracking = 0,
    }) => style?.copyWith(
      fontSize: size,
      height: _h(size, line),
      fontWeight: weight,
      letterSpacing: tracking,
      fontFeatures: _tabular,
    );

    return text.copyWith(
      displayLarge: heading(text.displayLarge, 48, 56, FontWeight.w700, -1.2),
      displayMedium: heading(text.displayMedium, 40, 48, FontWeight.w700, -1),
      displaySmall: heading(text.displaySmall, 32, 40, FontWeight.w700, -0.6),
      headlineLarge: heading(text.headlineLarge, 36, 44, FontWeight.w700, -0.8),
      headlineMedium: heading(
        text.headlineMedium,
        28,
        36,
        FontWeight.w700,
        -0.5,
      ),
      headlineSmall: heading(text.headlineSmall, 22, 30, FontWeight.w700, -0.3),
      titleLarge: heading(text.titleLarge, 18, 26, FontWeight.w700, -0.1),
      titleMedium: body(text.titleMedium, 16, 24, FontWeight.w600),
      titleSmall: body(text.titleSmall, 14, 20, FontWeight.w600),
      bodyLarge: body(text.bodyLarge, 16, 24, FontWeight.w400),
      bodyMedium: body(text.bodyMedium, 14, 20, FontWeight.w400),
      bodySmall: body(text.bodySmall, 12, 16, FontWeight.w400, tracking: 0.1),
      labelLarge: body(text.labelLarge, 14, 20, FontWeight.w600),
      labelMedium: body(
        text.labelMedium,
        12,
        16,
        FontWeight.w600,
        tracking: 0.1,
      ),
      labelSmall: body(text.labelSmall, 12, 16, FontWeight.w500, tracking: 0.1),
    );
  }
}
