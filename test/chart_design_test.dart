import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:motomileage/app/design_system/components/app_chart.dart';

void main() {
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
