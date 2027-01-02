import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:motomileage/app/controllers/dashboard_controller.dart';
import 'package:motomileage/app/views/fuel_entry_form_view.dart';
import 'package:motomileage/app/views/home_shell_view.dart';
import 'package:motomileage/app/views/month_recap_view.dart';
import 'package:motomileage/app/views/onboarding_view.dart';

import 'support/harness.dart';
import 'support/screens.dart';

const _capture = bool.fromEnvironment('CAPTURE');

/// Renders the README pictures to build/screens/readme_*.png:
/// `flutter test test/readme_screenshots_test.dart --dart-define=CAPTURE=true`
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadFonts);
  setUp(bindApp);
  tearDown(Get.reset);

  testWidgets('README pictures', skip: !_capture, (tester) async {
    await loadDemo();
    Future<void> shoot(
      String name,
      Widget page, {
      String? tab,
      Brightness brightness = Brightness.light,
    }) async {
      await pumpApp(
        tester,
        page,
        size: const Size(360, 720),
        brightness: brightness,
      );
      if (tab != null) {
        await tester.tap(find.text(tab).last);
        await settle(tester);
      }
      await capture(tester, 'readme_$name', pixelRatio: 2);
    }

    const shell = HomeShellView();
    await shoot('today', shell);
    await shoot('log', shell, tab: 'Log');
    await shoot('service', shell, tab: 'Service');
    await shoot('log-fuel', const FuelEntryFormView());
    await shoot(
      'insights',
      shell,
      tab: 'Insights',
      brightness: Brightness.dark,
    );
    await shoot('bike', allScreens()['bike']!(), brightness: Brightness.dark);
    await shoot(
      'month-review',
      MonthRecapView(month: Get.find<DashboardController>().recapMonth),
      brightness: Brightness.dark,
    );
    await shoot('today-dark', shell, brightness: Brightness.dark);
    for (final (name, language, brightness) in [
      ('onboarding', 'en', Brightness.light),
      ('onboarding-bn', 'bn', Brightness.dark),
    ]) {
      await pumpApp(
        tester,
        const OnboardingView(),
        size: const Size(360, 720),
        language: language,
        brightness: brightness,
      );
      for (var page = 1; page <= 5; page++) {
        await capture(tester, 'readme_$name-$page', pixelRatio: 2);
        if (page < 5) await tester.tap(find.byType(FilledButton));
        await settle(tester);
      }
    }
  });
}
