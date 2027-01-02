import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motomileage/app/constants.dart';
import 'package:motomileage/app/design_system/tokens/app_typography.dart';
import 'package:motomileage/app/theme/app_theme.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    // Use the shipped fonts, not the test runner's fixed-width Ahem font.
    await (FontLoader(AppTypography.bodyFamily)
          ..addFont(rootBundle.load('assets/fonts/inter/Inter-Variable.ttf')))
        .load();
  });

  test('metric digits occupy equal widths in the bundled font', () {
    final theme = AppTheme.fromPreset(AppThemePreset.lavenderHaze);
    for (final style in [
      theme.textTheme.displayMedium,
      AppTypography.metric(theme.textTheme.titleLarge),
      theme.textTheme.bodyMedium,
    ]) {
      double width(String value) {
        final painter = TextPainter(
          text: TextSpan(text: value, style: style),
          textDirection: TextDirection.ltr,
        )..layout();
        final result = painter.width;
        painter.dispose();
        return result;
      }

      expect(width('111.11'), closeTo(width('888.88'), 0.01));
    }
  });
}
