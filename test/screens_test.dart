import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:motomileage/app/localization/app_translations.dart';

import 'support/harness.dart';
import 'support/screens.dart';

/// Set with `--dart-define=CAPTURE=true` to write build/screens/*.png.
const _capture = bool.fromEnvironment('CAPTURE');

/// Guards the loops below: each pass must really show its own screen.
void _expectOpen(String name) {
  final home = allScreens()[name]!();
  final view = home is Scaffold ? home.body! : home;
  expect(find.byType(view.runtimeType), findsOneWidget, reason: name);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadFonts);
  setUp(bindApp);
  tearDown(Get.reset);

  for (final language in AppTranslations.supportedLanguageCodes) {
    testWidgets('every screen fits a 320 dp phone in "$language"', (
      tester,
    ) async {
      await loadDemo();
      for (final screen in allScreens().entries) {
        for (final scale in [1.0, 2.0]) {
          await pumpApp(
            tester,
            screen.value(),
            size: const Size(320, 640),
            textScale: scale,
            language: language,
          );
          _expectOpen(screen.key);
          await scrollThrough(tester, '${screen.key} at ${scale}x');
        }
      }
    });
  }

  testWidgets('every screen is flat in light and dark', (tester) async {
    await loadDemo();
    for (final brightness in Brightness.values) {
      for (final screen in allScreens().entries) {
        final reason = '${screen.key} ${brightness.name}';
        await pumpApp(tester, screen.value(), brightness: brightness);
        _expectOpen(screen.key);
        expect(tester.takeException(), isNull, reason: reason);
        for (final item in tester.widgetList<Material>(find.byType(Material))) {
          expect(item.elevation, 0, reason: reason);
        }
        for (final item in tester.widgetList<DecoratedBox>(
          find.byType(DecoratedBox),
        )) {
          final decoration = item.decoration;
          if (decoration is! BoxDecoration) continue;
          expect(decoration.boxShadow ?? [], isEmpty, reason: reason);
          expect(decoration.gradient, isNull, reason: reason);
        }
        if (_capture) await capture(tester, '${screen.key}_${brightness.name}');
      }
    }
  });

  testWidgets('screens meet tap size and label guidelines', (tester) async {
    final semantics = tester.ensureSemantics();
    await loadDemo();
    for (final screen in allScreens().entries) {
      await pumpApp(tester, screen.value());
      _expectOpen(screen.key);
      await expectLater(
        tester,
        meetsGuideline(androidTapTargetGuideline),
        reason: screen.key,
      );
      await expectLater(
        tester,
        meetsGuideline(labeledTapTargetGuideline),
        reason: screen.key,
      );
    }
    semantics.dispose();
  });
}
