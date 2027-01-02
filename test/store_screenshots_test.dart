import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:motomileage/app/controllers/dashboard_controller.dart';
import 'package:motomileage/app/views/fuel_entry_form_view.dart';
import 'package:motomileage/app/views/home_shell_view.dart';
import 'package:motomileage/app/views/month_recap_view.dart';

import 'support/harness.dart';
import 'support/screens.dart';

const _capture = bool.fromEnvironment('CAPTURE');

/// Renders the app screens for the Play Store pictures to
/// build/screens/store_*.png; `tool/build_store_images.py` frames them:
/// `flutter test test/store_screenshots_test.dart --dart-define=CAPTURE=true`
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadFonts);
  setUp(bindApp);
  tearDown(Get.reset);

  testWidgets('Play Store screens', skip: !_capture, (tester) async {
    await loadDemo();

    Future<void> shoot(
      String name,
      Widget page, {
      String? tab,
      String? scrollTo,
      Map<String, String> fill = const {},
      bool dark = false,
    }) async {
      await pumpApp(
        tester,
        page,
        size: const Size(360, 720),
        brightness: dark ? Brightness.dark : Brightness.light,
      );
      if (tab != null) {
        await tester.tap(find.text(tab).last);
        await settle(tester);
      }
      for (final MapEntry(:key, :value) in fill.entries) {
        await tester.enterText(find.widgetWithText(TextField, key), value);
      }
      if (fill.isNotEmpty) {
        FocusManager.instance.primaryFocus?.unfocus();
        await settle(tester);
      }
      if (scrollTo != null) {
        await tester.scrollUntilVisible(
          find.text(scrollTo),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await Scrollable.ensureVisible(tester.element(find.text(scrollTo)));
        await settle(tester);
      }
      await capture(tester, 'store_$name', pixelRatio: 3);
    }

    const shell = HomeShellView();
    final recap = MonthRecapView(
      month: Get.find<DashboardController>().recapMonth,
    );
    await shoot('today', shell);
    await shoot(
      'fuel',
      const FuelEntryFormView(),
      fill: {'Odometer': '22010', 'Quantity': '4.25'},
    );
    await shoot('service', shell, tab: 'Service', dark: true);
    await shoot('insights', shell, tab: 'Insights');
    await shoot('month', recap);
    await shoot(
      'papers',
      allScreens()['bike']!(),
      scrollTo: 'Papers',
      dark: true,
    );
    await shoot('data', allScreens()['settings']!(), scrollTo: 'Your data');
  });
}
