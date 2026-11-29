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
import 'package:motomileage/app/views/home_shell_view.dart';
import 'package:motomileage/app/views/maintenance_view.dart';
import 'package:motomileage/app/views/onboarding_view.dart';
import 'package:motomileage/app/views/settings_view.dart';
import 'package:motomileage/app/views/tips_view.dart';
import 'package:motomileage/app/views/bike_form_view.dart';
import 'package:motomileage/app/views/fuel_entry_form_view.dart';
import 'package:motomileage/app/views/maintenance_form_view.dart';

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
          const BikeFormView(),
          const FuelEntryFormView(),
          const MaintenanceFormView(),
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

  testWidgets('home forms and metric explanations open as full-screen routes', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(430, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      GetMaterialApp(
        theme: AppTheme.fromPreset(AppThemePreset.lavenderBloom),
        home: const HomeShellView(),
      ),
    );
    await tester.pumpAndSettle();
    final fuelCount = Get.find<FuelController>().entries.length;
    for (final action in ['Log Refuel', 'Record Service']) {
      await tester.ensureVisible(find.text(action));
      await tester.pumpAndSettle();
      final homeScroll = find.descendant(
        of: find.byType(HomeView),
        matching: find.byType(Scrollable),
      );
      final offset = tester.state<ScrollableState>(homeScroll).position.pixels;
      await tester.tap(find.text(action));
      await tester.pumpAndSettle();
      expect(find.byType(BottomSheet), findsNothing);
      expect(find.byType(Form), findsOneWidget);
      expect(find.byType(BackButton), findsOneWidget);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(
        tester.state<ScrollableState>(homeScroll).position.pixels,
        closeTo(offset, 1),
      );
    }
    expect(Get.find<FuelController>().entries.length, fuelCount);
    expect(Get.find<MaintenanceController>().entries, isEmpty);
    final homeScroll = find.descendant(
      of: find.byType(HomeView),
      matching: find.byType(Scrollable),
    );
    tester.state<ScrollableState>(homeScroll).position.jumpTo(0);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byIcon(Icons.info_outline_rounded).first);
    await tester.tap(find.byIcon(Icons.info_outline_rounded).first);
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsNothing);
    expect(find.byType(BackButton), findsOneWidget);
    expect(find.textContaining('Average of all valid mileage'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.byType(HomeView), findsOneWidget);
    expectFlat(tester, 'returned home');
  });

  testWidgets(
    'Insights and station report explanations use full-screen pages',
    (tester) async {
      for (final page in <Widget>[
        const DashboardView(),
        const FuelStationReportView(),
      ]) {
        await tester.pumpWidget(
          GetMaterialApp(
            theme: AppTheme.fromPreset(AppThemePreset.lavenderBloom),
            home: Scaffold(body: page),
          ),
        );
        await tester.pumpAndSettle();
        final action = page is DashboardView
            ? find.byTooltip('How this metric is derived').first
            : find.byTooltip('How this report works');
        await tester.tap(action);
        await tester.pumpAndSettle();
        expect(find.byType(BottomSheet), findsNothing);
        expect(find.byType(BackButton), findsOneWidget);
        expect(
          find.textContaining(
            page is DashboardView
                ? 'Average of all valid mileage'
                : 'Each station groups entries',
          ),
          findsOneWidget,
        );
        await tester.pageBack();
        await tester.pumpAndSettle();
        expectFlat(tester, '${page.runtimeType} info returned');
      }
    },
  );

  for (final module in ['bike', 'fuel', 'maintenance']) {
    testWidgets('editing a $module preserves its record and applies changes', (
      tester,
    ) async {
      final bike = Get.find<BikeController>();
      final fuel = Get.find<FuelController>();
      final maintenance = Get.find<MaintenanceController>();
      if (module == 'maintenance') {
        await maintenance.addEntry(
          type: MaintenanceType.oilChange,
          odometer: 1500,
          date: DateTime(2026, 1, 1),
          notes: 'Before',
          nextDueOdometer: 2000,
        );
      }
      final existingFuel = fuel.entries.first;
      final existingService = maintenance.entries.firstOrNull;
      final page = module == 'bike'
          ? BikeFormView(bike: bike.bikes.first)
          : module == 'fuel'
          ? FuelEntryFormView(entry: existingFuel)
          : MaintenanceFormView(entry: existingService);
      await tester.pumpWidget(
        GetMaterialApp(
          theme: AppTheme.fromPreset(AppThemePreset.lavenderBloom),
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => Navigator.of(
                  context,
                ).push<void>(MaterialPageRoute(builder: (_) => page)),
                child: const Text('Edit record'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Edit record'));
      await tester.pumpAndSettle();
      final fields = find.byType(TextFormField);
      final target = fields.at(
        module == 'bike'
            ? 0
            : module == 'fuel'
            ? 2
            : 1,
      );
      await tester.ensureVisible(target);
      await tester.enterText(
        target,
        module == 'bike'
            ? 'Updated Ride'
            : module == 'fuel'
            ? '20'
            : '2500',
      );
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      final label = module == 'bike'
          ? 'Update Bike'
          : module == 'fuel'
          ? 'Update Entry'
          : 'Update Maintenance';
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
      expect(find.byType(Form), findsNothing);
      if (module == 'bike') {
        expect(bike.bikes.length, 1);
        expect(bike.bikes.first.id, 'bike');
        expect(bike.bikes.first.name, 'Updated Ride');
        expect(bike.bikes.first.manufacturer, 'Honda');
      } else if (module == 'fuel') {
        expect(fuel.entries.length, 3);
        expect(
          fuel.entries
              .singleWhere((entry) => entry.id == existingFuel.id)
              .totalCost,
          20,
        );
        expect(
          fuel.entries
              .singleWhere((entry) => entry.id == existingFuel.id)
              .stationName,
          'Central Filling Station',
        );
      } else {
        expect(maintenance.entries.length, 1);
        expect(maintenance.entries.first.id, existingService!.id);
        expect(maintenance.entries.first.nextDueOdometer, 2500);
        expect(maintenance.entries.first.notes, 'Before');
      }
      expectFlat(tester, '$module edited');
    });
  }

  testWidgets('invalid saves stay on the form and reveal field errors', (
    tester,
  ) async {
    await tester.pumpWidget(
      GetMaterialApp(
        theme: AppTheme.fromPreset(AppThemePreset.lavenderBloom),
        home: const BikeFormView(),
      ),
    );
    await tester.tap(find.text('Save Bike'));
    await tester.pumpAndSettle();
    expect(find.byType(Form), findsOneWidget);
    expect(find.text('Required'), findsNWidgets(3));
    expect(Get.find<BikeController>().bikes.length, 1);
    expect(tester.takeException(), isNull);
  });

  for (final form in <Widget>[
    const BikeFormView(),
    const FuelEntryFormView(),
    const MaintenanceFormView(),
  ]) {
    testWidgets(
      '${form.runtimeType} stays flat with the keyboard open and saves',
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
                  onPressed: () => Navigator.of(
                    context,
                  ).push<void>(MaterialPageRoute(builder: (_) => form)),
                  child: const Text('Open form'),
                ),
              ),
            ),
          ),
        );
        await tester.tap(find.text('Open form'));
        await tester.pumpAndSettle();
        expectFlat(tester, '${form.runtimeType} open');
        expect(find.byType(BottomSheet), findsNothing);
        expect(find.byType(BackButton), findsOneWidget);
        expect(tester.getSize(find.byType(Scaffold).last).height, 844);
        final fields = find.descendant(
          of: find.byType(Form),
          matching: find.byType(TextFormField),
        );
        final inputs = form is BikeFormView
            ? ['Weekend Ride', 'Yamaha', 'MT-07', '2024']
            : form is FuelEntryFormView
            ? ['1800', '5', '12']
            : ['1800', '2500', 'Oil checked'];
        for (var i = 0; i < inputs.length; i++) {
          await tester.ensureVisible(fields.at(i));
          await tester.enterText(fields.at(i), inputs[i]);
        }
        if (form is FuelEntryFormView) {
          await tester.ensureVisible(find.byTooltip('Show Optional'));
          await tester.tap(find.byTooltip('Show Optional'));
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
        expectFlat(tester, '${form.runtimeType} keyboard');
        tester.view.viewInsets = FakeViewPadding.zero;
        FocusManager.instance.primaryFocus?.unfocus();
        await tester.pumpAndSettle();
        final saveLabel = form is BikeFormView
            ? 'Save Bike'
            : form is FuelEntryFormView
            ? 'Save Entry'
            : 'Save Maintenance';
        final save = find.ancestor(
          of: find.text(saveLabel),
          matching: find.byWidgetPredicate((widget) => widget is FilledButton),
        );
        await tester.ensureVisible(save);
        await tester.pumpAndSettle();
        await tester.tap(save);
        await tester.pumpAndSettle();
        expect(find.byType(Form), findsNothing);
        if (form is BikeFormView) {
          expect(Get.find<BikeController>().bikes.last.name, 'Weekend Ride');
        } else if (form is FuelEntryFormView) {
          expect(Get.find<FuelController>().entries.last.totalCost, 12);
        } else {
          expect(
            Get.find<MaintenanceController>().entries.single.nextDueOdometer,
            2500,
          );
        }
        expectFlat(tester, '${form.runtimeType} saved');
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
