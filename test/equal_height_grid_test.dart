import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motomileage/app/constants.dart';
import 'package:motomileage/app/design_system/components/app_equal_height_grid.dart';
import 'package:motomileage/app/theme/app_theme.dart';
import 'package:motomileage/app/views/widgets/summary_card.dart';

void main() {
  testWidgets(
    'every row uses the tallest natural card and keeps actions working',
    (tester) async {
      tester.view.physicalSize = const Size(430, 1200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      var infoTaps = 0;
      final cards = <Widget>[
        const SummaryCard(
          key: ValueKey(0),
          title: 'Fuel Cost',
          value: 'BDT 11,864.36',
        ),
        const SummaryCard(
          key: ValueKey(1),
          title: 'This Month',
          value: 'BDT 0',
        ),
        const SummaryCard(
          key: ValueKey(2),
          title: 'Avg Refill Cost',
          value: 'BDT 539.29',
        ),
        SummaryCard(
          key: const ValueKey(3),
          title: 'Avg Cost / Distance',
          value: 'BDT/KM 3.31',
          onInfoTap: () => infoTaps++,
        ),
        const SummaryCard(
          key: ValueKey(4),
          title: 'Last 30 Days',
          value: 'BDT 0',
        ),
        SummaryCard(
          key: const ValueKey(5),
          title: '30D Change',
          value: '-100%',
          subtitle: 'vs previous 30 days',
          onInfoTap: () => infoTaps++,
        ),
      ];
      Widget harness(Widget child) => MaterialApp(
        theme: AppTheme.fromPreset(AppThemePreset.lavenderBloom),
        home: Scaffold(
          body: SingleChildScrollView(
            child: SizedBox(width: 430, child: child),
          ),
        ),
      );

      await tester.pumpWidget(
        harness(
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (final card in cards) SizedBox(width: 209, child: card),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      final natural = [
        for (var i = 0; i < cards.length; i++)
          tester.getSize(find.byKey(ValueKey(i))).height,
      ];
      final tallest = natural.reduce(math.max);
      expect(
        natural.toSet().length,
        greaterThan(1),
        reason: 'Fixture must have different natural heights',
      );

      await tester.pumpWidget(
        harness(AppEqualHeightGrid(crossAxisCount: 2, children: cards)),
      );
      await tester.pumpAndSettle();
      for (var i = 0; i < cards.length; i++) {
        expect(
          tester.getSize(find.byKey(ValueKey(i))).height,
          closeTo(tallest, 0.01),
        );
      }
      final rowGap =
          tester.getTopLeft(find.byKey(const ValueKey(2))).dy -
          tester.getTopLeft(find.byKey(const ValueKey(0))).dy;
      expect(rowGap, closeTo(tallest + 12, 0.01));
      final info = find.descendant(
        of: find.byKey(const ValueKey(3)),
        matching: find.byType(IconButton),
      );
      await tester.ensureVisible(info);
      await tester.tap(info);
      expect(infoTaps, 1);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'grid remeasures when content, column count, width and text scale change',
    (tester) async {
      tester.view.physicalSize = const Size(430, 1200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      Future<List<Size>> render({
        required String value,
        required double width,
        required int columns,
        double scale = 1,
      }) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.fromPreset(AppThemePreset.lavenderBloom),
            home: Scaffold(
              body: MediaQuery(
                data: MediaQueryData(textScaler: TextScaler.linear(scale)),
                child: SingleChildScrollView(
                  child: SizedBox(
                    width: width,
                    child: AppEqualHeightGrid(
                      crossAxisCount: columns,
                      children: [
                        const SummaryCard(
                          key: ValueKey(0),
                          title: 'Fuel Cost',
                          value: 'BDT 0',
                        ),
                        SummaryCard(
                          key: const ValueKey(1),
                          title: '30D Change',
                          value: value,
                          subtitle: value.isEmpty
                              ? null
                              : 'vs previous 30 days',
                          onInfoTap: () {},
                        ),
                        const SummaryCard(
                          key: ValueKey(2),
                          title: 'This Month',
                          value: 'BDT 0',
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        final sizes = [
          for (var i = 0; i < 3; i++) tester.getSize(find.byKey(ValueKey(i))),
        ];
        expect(sizes.map((size) => size.height).toSet().length, 1);
        return sizes;
      }

      final initial = await render(value: '', width: 430, columns: 2);
      final expanded = await render(
        value: 'BDT 11,864.36 per month',
        width: 320,
        columns: 2,
        scale: 1.5,
      );
      expect(expanded.first.height, greaterThan(initial.first.height));
      final reduced = await render(value: '', width: 430, columns: 3);
      expect(reduced.first.height, lessThan(expanded.first.height));
      expect(reduced.first.width, closeTo((430 - 24) / 3, 0.01));
    },
  );
}
