import 'package:flutter/material.dart';

/// Bundled typefaces keep the same hierarchy online and offline.
///
/// Manrope gives page and section headings a rounded character. Inter keeps
/// controls, long text, and numbers legible at compact sizes. Unsupported scripts
/// continue through Flutter's platform font fallback (Chinese, Hindi, Bengali).
abstract final class AppTypography {
  static const bodyFamily = 'Inter';
  static const headingFamily = 'Manrope';
  static const List<FontFeature> _tabular = [FontFeature.tabularFigures()];

  /// Numeric summaries use consistent digit widths, including smaller cards.
  static TextStyle? metric(TextStyle? base) => base?.copyWith(
    fontFamily: bodyFamily,
    fontFeatures: _tabular,
    letterSpacing: -0.4,
    fontWeight: FontWeight.w700,
  );

  /// Preserve the active ColorScheme's semantic text colors in every preset.
  static TextTheme build(TextTheme base) {
    final text = base.apply(fontFamily: bodyFamily);
    return text.copyWith(
      displayLarge: metric(
        text.displayLarge,
      )?.copyWith(fontSize: 44, height: 1.12, letterSpacing: -1.2),
      displayMedium: metric(
        text.displayMedium,
      )?.copyWith(fontSize: 40, height: 1.15, letterSpacing: -1),
      displaySmall: metric(
        text.displaySmall,
      )?.copyWith(fontSize: 36, height: 1.17, letterSpacing: -0.8),
      headlineLarge: text.headlineLarge?.copyWith(
        fontFamily: headingFamily,
        fontSize: 32,
        height: 1.2,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.8,
      ),
      headlineMedium: text.headlineMedium?.copyWith(
        fontFamily: headingFamily,
        fontSize: 26,
        height: 1.25,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.5,
      ),
      headlineSmall: text.headlineSmall?.copyWith(
        fontFamily: headingFamily,
        fontSize: 22,
        height: 1.27,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
      ),
      titleLarge: text.titleLarge?.copyWith(
        fontFamily: headingFamily,
        fontSize: 20,
        height: 1.3,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.2,
      ),
      titleMedium: text.titleMedium?.copyWith(
        fontSize: 17,
        height: 1.35,
        fontWeight: FontWeight.w600,
        letterSpacing: 0,
        fontFeatures: _tabular,
      ),
      titleSmall: text.titleSmall?.copyWith(
        fontSize: 15,
        height: 1.35,
        fontWeight: FontWeight.w600,
        letterSpacing: 0,
        fontFeatures: _tabular,
      ),
      bodyLarge: text.bodyLarge?.copyWith(
        fontSize: 15,
        height: 1.5,
        fontWeight: FontWeight.w400,
        letterSpacing: 0,
        fontFeatures: _tabular,
      ),
      bodyMedium: text.bodyMedium?.copyWith(
        fontSize: 14,
        height: 1.45,
        fontWeight: FontWeight.w400,
        letterSpacing: 0,
        fontFeatures: _tabular,
      ),
      bodySmall: text.bodySmall?.copyWith(
        fontSize: 12,
        height: 1.45,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.1,
        fontFeatures: _tabular,
      ),
      labelLarge: text.labelLarge?.copyWith(
        fontSize: 14,
        height: 1.3,
        fontWeight: FontWeight.w600,
        letterSpacing: 0,
      ),
      labelMedium: text.labelMedium?.copyWith(
        fontSize: 12,
        height: 1.35,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.1,
      ),
      labelSmall: text.labelSmall?.copyWith(
        fontSize: 11,
        height: 1.35,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.1,
      ),
    );
  }
}
