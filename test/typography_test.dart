import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motomileage/app/constants.dart';
import 'package:motomileage/app/design_system/components/app_home_widgets.dart';
import 'package:motomileage/app/design_system/tokens/app_typography.dart';
import 'package:motomileage/app/theme/app_theme.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    // Use the shipped fonts, not the test runner's fixed-width Ahem font.
    for (final (family, path) in [
      (AppTypography.bodyFamily, 'assets/fonts/inter/Inter-Variable.ttf'),
      (
        AppTypography.headingFamily,
        'assets/fonts/manrope/Manrope-Variable.ttf',
      ),
    ]) {
      await (FontLoader(family)..addFont(rootBundle.load(path))).load();
    }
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

  for (final scale in [1.0, 1.5, 2.0]) {
    testWidgets('bundled typography fits narrow metric cards at ${scale}x', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.fromPreset(AppThemePreset.lavenderHaze),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(scale)),
            child: child!,
          ),
          home: const Scaffold(
            body: SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: AppHeroCard(
                  mileage: '42.50',
                  mileageUnit: 'KM/Liter',
                  totalDistance: '12,480',
                  distanceUnit: 'KM',
                  refills: '28',
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
}
