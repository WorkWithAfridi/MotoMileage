import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motomileage/app/constants.dart';
import 'package:motomileage/app/design_system/components/app_floating_navigation.dart';
import 'package:motomileage/app/design_system/components/app_home_widgets.dart';
import 'package:motomileage/app/theme/app_theme.dart';

Widget _harness(Widget child, AppThemePreset preset) {
  return MaterialApp(
    theme: AppTheme.fromPreset(preset),
    home: Scaffold(body: Center(child: child)),
  );
}

void main() {
  const destinations = [
    AppNavDestination(icon: Icons.home_outlined, label: 'Home'),
    AppNavDestination(icon: Icons.local_gas_station_outlined, label: 'Fuel'),
    AppNavDestination(icon: Icons.build_outlined, label: 'Maintenance'),
    AppNavDestination(icon: Icons.insights_outlined, label: 'Insights'),
    AppNavDestination(icon: Icons.settings_outlined, label: 'Settings'),
  ];

  testWidgets('floating navigation reports taps and marks the active tab', (
    tester,
  ) async {
    var selected = 0;
    await tester.pumpWidget(
      _harness(
        AppFloatingNavigation(
          destinations: destinations,
          selectedIndex: selected,
          onDestinationSelected: (value) => selected = value,
        ),
        AppThemePreset.lavenderHaze,
      ),
    );

    final fuel = find.bySemanticsLabel('Fuel');
    expect(fuel, findsOneWidget);
    await tester.tap(fuel);
    await tester.pumpAndSettle();
    expect(selected, 1);
  });

  testWidgets('navigation and hero render without overflow at 320 dp', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      _harness(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const AppHeroCard(
              mileage: '42.50',
              mileageUnit: 'KM/Liter',
              totalDistance: '12,480',
              distanceUnit: 'KM',
              refills: '28',
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 68,
              child: AppFloatingNavigation(
                destinations: destinations,
                selectedIndex: 2,
                onDestinationSelected: (_) {},
              ),
            ),
          ],
        ),
        AppThemePreset.lavenderHaze,
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.text('42.50'), findsOneWidget);
    expect(find.text('Total Refills'), findsOneWidget);
  });

  testWidgets('hero and navigation render in every theme preset', (
    tester,
  ) async {
    for (final preset in AppThemePreset.values) {
      await tester.pumpWidget(
        _harness(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const AppHeroCard(
                mileage: '38.20',
                mileageUnit: 'KM/Liter',
                totalDistance: '9,300',
                distanceUnit: 'KM',
                refills: '17',
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 68,
                child: AppFloatingNavigation(
                  destinations: destinations,
                  selectedIndex: 0,
                  onDestinationSelected: (_) {},
                ),
              ),
            ],
          ),
          preset,
        ),
      );
      await tester.pumpAndSettle();
      expect(
        tester.takeException(),
        isNull,
        reason: '${preset.name} failed to render',
      );
    }
  });
}
