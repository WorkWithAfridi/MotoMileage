import 'package:flutter/material.dart';

/// Inter throughout, bundled so the hierarchy is identical offline.
///
/// Big tabular numerals (800, tight tracking) do the work cards used to do:
/// hero 72 · stats 28 · section titles 22–24. Body stays 400–600. Unsupported
/// scripts (Chinese, Hindi, Bengali) continue through Flutter's platform font
/// fallback, so heading line heights leave room for their marks.
abstract final class AppTypography {
  static const bodyFamily = 'Inter';
  static const headingFamily = 'Inter';
  static const List<FontFeature> _tabular = [FontFeature.tabularFigures()];

  static double _h(double size, double line) => line / size;

  /// Tabular figures for stats and comparable data.
  static TextStyle? metric(TextStyle? base) => base?.copyWith(
    fontFamily: bodyFamily,
    fontFeatures: _tabular,
    letterSpacing: -0.8,
    fontWeight: FontWeight.w800,
  );

  /// The single large reading on a screen.
  static TextStyle? heroMetric(TextStyle? base) => base?.copyWith(
    fontFamily: headingFamily,
    fontFeatures: _tabular,
    fontSize: 72,
    height: 1,
    letterSpacing: -3.6,
    fontWeight: FontWeight.w800,
  );

  /// Small capitals-style label above a figure.
  static TextStyle? overline(TextStyle? base) =>
      base?.copyWith(letterSpacing: 0.6, fontWeight: FontWeight.w600);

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
      displayLarge: heading(text.displayLarge, 48, 56, FontWeight.w800, -2),
      displayMedium: heading(text.displayMedium, 40, 48, FontWeight.w800, -1.6),
      displaySmall: heading(text.displaySmall, 32, 40, FontWeight.w800, -1.2),
      headlineLarge: heading(text.headlineLarge, 36, 44, FontWeight.w800, -1.4),
      headlineMedium: heading(
        text.headlineMedium,
        28,
        36,
        FontWeight.w800,
        -0.9,
      ),
      headlineSmall: heading(text.headlineSmall, 22, 30, FontWeight.w800, -0.6),
      titleLarge: heading(text.titleLarge, 18, 26, FontWeight.w700, -0.3),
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
