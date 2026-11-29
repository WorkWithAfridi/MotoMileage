import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:motomileage/app/bindings/initial_binding.dart';
import 'package:motomileage/app/constants.dart';
import 'package:motomileage/app/controllers/bike_controller.dart';
import 'package:motomileage/app/controllers/fuel_controller.dart';
import 'package:motomileage/app/controllers/maintenance_controller.dart';
import 'package:motomileage/app/services/local_storage_service.dart';
import 'package:motomileage/app/theme/app_theme.dart';
import 'package:motomileage/app/views/dashboard_view.dart';
import 'package:motomileage/app/views/fuel_logs_view.dart';
import 'package:motomileage/app/views/fuel_station_report_view.dart';
import 'package:motomileage/app/views/home_view.dart';
import 'package:motomileage/app/views/maintenance_view.dart';
import 'package:motomileage/app/views/onboarding_view.dart';
import 'package:motomileage/app/views/settings_view.dart';
import 'package:motomileage/app/views/tips_view.dart';
import 'package:motomileage/app/views/widgets/bike_form_sheet.dart';
import 'package:motomileage/app/views/widgets/fuel_entry_form_sheet.dart';
import 'package:motomileage/app/views/widgets/maintenance_form_sheet.dart';

void main() {
  setUp(() async {
    Get.reset();
    final storage = _MemoryStorage();
    await storage.setJsonList(StorageKeys.bikes, [
      {
        'id': 'bike',
        'name': 'City Rider',
        'manufacturer': 'Honda',
        'model': 'CB',
        'distanceUnit': 'km',
        'fuelUnit': 'liters',
      },
    ]);
    await storage.setString(StorageKeys.activeBikeId, 'bike');
    await storage.setJsonList(StorageKeys.fuelLogs('bike'), [
      for (var i = 0; i < 3; i++)
        {
          'id': 'fuel-$i',
          'bikeId': 'bike',
          'odometer': 1000 + i * 200,
          'fuelQuantity': 5,
          'totalCost': 10,
          'fuelType': 'petrol',
          'tripDistance': i == 0 ? null : 200,
          'mileage': i == 0 ? null : 40,
          'stationName': 'Central Filling Station',
          'date': DateTime(2026, 1, i + 1).toIso8601String(),
        },
    ]);
    Get.put<LocalStorageService>(storage, permanent: true);
    InitialBinding().dependencies();
  });
  tearDown(() => Get.reset());

  void expectFlat(WidgetTester tester, String reason) {
    for (final material in tester.widgetList<Material>(find.byType(Material))) {
      expect(material.elevation, 0, reason: reason);
    }
    for (final box in tester.widgetList<DecoratedBox>(
      find.byType(DecoratedBox),
    )) {
      final decoration = box.decoration;
      if (decoration is BoxDecoration) {
        expect(decoration.boxShadow ?? [], isEmpty, reason: reason);
      }
    }
    expect(tester.takeException(), isNull, reason: reason);
  }

  testWidgets('all pages use flat surfaces at compact and large text sizes', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    for (final preset in [
      AppThemePreset.lavenderBloom,
      AppThemePreset.lavenderNight,
    ]) {
      for (final size in [(320.0, 1.0), (430.0, 1.3)]) {
        tester.view.physicalSize = Size(size.$1, 800);
        for (final page in <Widget>[
          HomeView(),
          const FuelLogsView(),
          const MaintenanceView(),
          const DashboardView(),
          const SettingsView(),
          const TipsView(),
          const FuelStationReportView(),
          const OnboardingView(),
        ]) {
          final reason = '${page.runtimeType} ${preset.name} $size';
          await tester.pumpWidget(
            GetMaterialApp(
              theme: AppTheme.fromPreset(preset),
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: TextScaler.linear(size.$2)),
                child: child!,
              ),
              home: Scaffold(
                body: KeyedSubtree(key: UniqueKey(), child: page),
              ),
            ),
          );
          await tester.pumpAndSettle();
          expectFlat(tester, reason);
          // Exercise below-the-fold cards as well as the initial viewport.
          final lists = find.byWidgetPredicate(
            (widget) =>
                widget is Scrollable &&
                widget.axisDirection == AxisDirection.down,
          );
          if (lists.evaluate().isNotEmpty) {
            final scroll = tester.state<ScrollableState>(lists.first).position;
            for (var step = 0; step < 3; step++) {
              scroll.jumpTo(scroll.maxScrollExtent * (step + 1) / 3);
              await tester.pumpAndSettle();
              expectFlat(tester, reason);
            }
          }
        }
      }
    }
  });

  for (final sheet in <Widget>[
    const BikeFormSheet(),
    const FuelEntryFormSheet(),
    const MaintenanceFormSheet(),
  ]) {
    testWidgets(
      '${sheet.runtimeType} stays flat with the keyboard open and saves',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          GetMaterialApp(
            theme: AppTheme.fromPreset(AppThemePreset.lavenderNight),
            home: Scaffold(
              body: Builder(
                builder: (context) => TextButton(
                  onPressed: () => showModalBottomSheet<void>(
                    context: context,
                    showDragHandle: true,
                    isScrollControlled: true,
                    builder: (_) => sheet,
                  ),
                  child: const Text('Open form'),
                ),
              ),
            ),
          ),
        );
        await tester.tap(find.text('Open form'));
        await tester.pumpAndSettle();
        expectFlat(tester, '${sheet.runtimeType} open');
        final fields = find.descendant(
          of: find.byType(Form),
          matching: find.byType(TextFormField),
        );
        final inputs = sheet is BikeFormSheet
            ? ['Weekend Ride', 'Yamaha', 'MT-07', '2024']
            : sheet is FuelEntryFormSheet
            ? ['1800', '5', '12']
            : ['1800', '2500', 'Oil checked'];
        for (var i = 0; i < inputs.length; i++) {
          await tester.ensureVisible(fields.at(i));
          await tester.enterText(fields.at(i), inputs[i]);
        }
        if (sheet is FuelEntryFormSheet) {
          await tester.ensureVisible(find.text('Show Optional'));
          await tester.tap(find.text('Show Optional'));
          await tester.pumpAndSettle();
          final station = find.byWidgetPredicate(
            (widget) =>
                widget is TextField &&
                widget.decoration?.labelText == 'Station Name',
          );
          await tester.ensureVisible(station);
          await tester.enterText(station, 'Cen');
          await tester.pumpAndSettle();
          expectFlat(tester, 'station suggestions');
          await tester.tap(find.text('Central Filling Station'));
          await tester.pumpAndSettle();
        }
        tester.view.viewInsets = const FakeViewPadding(bottom: 280);
        await tester.pumpAndSettle();
        expectFlat(tester, '${sheet.runtimeType} keyboard');
        tester.view.viewInsets = FakeViewPadding.zero;
        FocusManager.instance.primaryFocus?.unfocus();
        await tester.pumpAndSettle();
        final saveLabel = sheet is BikeFormSheet
            ? 'Save Bike'
            : sheet is FuelEntryFormSheet
            ? 'Save Entry'
            : 'Save Maintenance';
        final save = find.widgetWithText(FilledButton, saveLabel);
        await tester.ensureVisible(save);
        await tester.pumpAndSettle();
        await tester.tap(save);
        await tester.pumpAndSettle();
        expect(find.byType(Form), findsNothing);
        if (sheet is BikeFormSheet) {
          expect(Get.find<BikeController>().bikes.last.name, 'Weekend Ride');
        } else if (sheet is FuelEntryFormSheet) {
          expect(Get.find<FuelController>().entries.last.totalCost, 12);
        } else {
          expect(
            Get.find<MaintenanceController>().entries.single.nextDueOdometer,
            2500,
          );
        }
        expectFlat(tester, '${sheet.runtimeType} saved');
      },
    );
  }
}

class _MemoryStorage extends LocalStorageService {
  final Map<String, String> _values = {};
  @override
  String? getString(String key) => _values[key];
  @override
  Future<void> setString(String key, String value) async =>
      _values[key] = value;
}
