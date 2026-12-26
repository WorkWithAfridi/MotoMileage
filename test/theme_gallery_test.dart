import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motomileage/app/constants.dart';
import 'package:motomileage/app/design_system/components/app_theme_gallery.dart';
import 'package:motomileage/app/theme/app_theme.dart';

void main() {
  for (final brightness in Brightness.values) {
    testWidgets('appearance picker selects each mode ($brightness)', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      var selected = AppThemeMode.system;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.forBrightness(brightness),
          home: Scaffold(
            body: SingleChildScrollView(
              child: StatefulBuilder(
                builder: (context, setState) => AppThemeGallery(
                  selected: selected,
                  onSelected: (value) => setState(() => selected = value),
                ),
              ),
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      for (final mode in AppThemeMode.values) {
        final label = find.text(appThemeModeLabel(mode));
        expect(label, findsOneWidget);
        await tester.tap(label);
        await tester.pumpAndSettle();
        expect(selected, mode);
        expect(
          tester.getSemantics(find.bySemanticsLabel(appThemeModeLabel(mode))),
          isSemantics(isSelected: true, isButton: true),
        );
      }
      expect(tester.takeException(), isNull);
    });
  }
}
