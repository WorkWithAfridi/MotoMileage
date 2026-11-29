import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:motomileage/app/constants.dart';
import 'package:motomileage/app/design_system/components/app_chart.dart';
import 'package:motomileage/app/design_system/theme/app_palette.dart';
import 'package:motomileage/app/theme/app_theme.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    for (final family in ['Inter', 'Manrope']) {
      await (FontLoader(family)..addFont(
            rootBundle.load(
              'assets/fonts/${family.toLowerCase()}/$family-Variable.ttf',
            ),
          ))
          .load();
    }
  });

  for (final scale in [1.0, 2.0]) {
    testWidgets('chart family fits 320 dp at $scale text size', (tester) async {
      tester.view.physicalSize = const Size(320, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      for (final preset in [
        AppThemePreset.lavenderBloom,
        AppThemePreset.lavenderNight,
      ]) {
        final theme = AppTheme.fromPreset(preset);
        final palette = theme.extension<AppPalette>()!;
        await tester.pumpWidget(
          MaterialApp(
            theme: theme,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: TextScaler.linear(scale)),
              child: child!,
            ),
            home: Scaffold(
              body: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      AppChartCard(
                        title: 'Cost Per Distance Trend',
                        icon: Icons.show_chart_rounded,
                        surface: palette.expenseSurface,
                        foreground: palette.expenseForeground,
                        value: 'USD/KM 0.18',
                        subtitle: 'Compared with previous refill',
                        onInfoTap: () {},
                        footer: const AppChartDateRange(
                          first: 'Nov 1, 2026',
                          last: 'Nov 29, 2026',
                        ),
                        child: AppLinePlot(
                          points: const [
                            AppChartPoint('Nov 1', 0.18),
                            AppChartPoint('Nov 29', 0.12),
                          ],
                          foreground: palette.expenseForeground,
                          surface: palette.expenseSurface,
                          unit: 'USD/KM',
                          precision: 2,
                        ),
                      ),
                      AppChartCard(
                        title: 'Monthly Expense',
                        icon: Icons.bar_chart_rounded,
                        surface: palette.expenseSurface,
                        foreground: palette.expenseForeground,
                        value: 'USD 0',
                        child: AppBarPlot(
                          points: const [AppChartPoint('Nov 2026', 0)],
                          foreground: palette.expenseForeground,
                          surface: palette.expenseSurface,
                          unit: 'USD',
                          precision: 2,
                        ),
                      ),
                      AppChartCard(
                        title: 'Fuel Type Cost Split',
                        icon: Icons.donut_small_rounded,
                        surface: palette.fuelSurface,
                        foreground: palette.fuelForeground,
                        child: AppDonutPlot(
                          points: const [
                            AppChartPoint('Premium unleaded petrol', 30),
                            AppChartPoint('Regular petrol', 20),
                          ],
                          colors: [
                            palette.fuelForeground,
                            palette.analyticsForeground,
                          ],
                          foreground: palette.fuelForeground,
                          unit: 'USD',
                          precision: 2,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final position = tester
            .state<ScrollableState>(find.byType(Scrollable).first)
            .position;
        for (var offset = 0.0; ; offset += 250) {
          position.jumpTo(offset.clamp(0, position.maxScrollExtent));
          await tester.pumpAndSettle();
          expect(
            tester.takeException(),
            isNull,
            reason: '${preset.name} scale $scale offset $offset',
          );
          if (offset >= position.maxScrollExtent) break;
        }
      }
    });
  }

  testWidgets(
    'single-reading chart exposes its exact value to screen readers',
    (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AppLinePlot(
              points: const [AppChartPoint('Nov 29, 2026', 0.125)],
              foreground: Colors.blue,
              surface: Colors.white,
              unit: 'USD/KM',
              precision: 3,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.bySemanticsLabel('Nov 29, 2026: 0.125 USD/KM'),
        findsOneWidget,
      );
      expect(find.byType(LineChart), findsOneWidget);
      semantics.dispose();
      expect(tester.takeException(), isNull);
    },
  );
}
