import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motomileage/app/constants.dart';
import 'package:motomileage/app/design_system/components/app_theme_gallery.dart';
import 'package:motomileage/app/theme/app_theme.dart';

void main() {
  testWidgets('gallery shows all presets and selects each new theme', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    AppThemePreset selected = AppThemePreset.arcticBlue;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.fromPreset(AppThemePreset.arcticBlue),
        home: Scaffold(
          body: SingleChildScrollView(
            child: AppThemeGallery(
              selected: selected,
              labelFor: (preset) => preset.name,
              onSelected: (value) => selected = value,
            ),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    for (final preset in AppThemePreset.values) {
      expect(find.text(preset.name), findsOneWidget);
    }

    for (final preset in [
      AppThemePreset.lavenderBloom,
      AppThemePreset.lavenderNight,
      AppThemePreset.mintDaybreak,
    ]) {
      await tester.scrollUntilVisible(find.text(preset.name), 120);
      await tester.pumpAndSettle();
      await tester.tap(find.text(preset.name));
      await tester.pumpAndSettle();
      expect(selected, preset);
    }
    expect(tester.takeException(), isNull);
  });
}
