import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/services.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:get/get.dart';
import 'package:motomileage/app/constants.dart';
import 'package:motomileage/app/controllers/bike_controller.dart';
import 'package:motomileage/app/controllers/dashboard_controller.dart';
import 'package:motomileage/app/controllers/fuel_controller.dart';
import 'package:motomileage/app/controllers/maintenance_controller.dart';
import 'package:motomileage/app/controllers/settings_controller.dart';
import 'package:motomileage/app/models/app_settings.dart';
import 'package:motomileage/app/models/bike.dart';
import 'package:motomileage/app/models/fuel_log_entry.dart';
import 'package:motomileage/app/models/maintenance_entry.dart';
import 'package:motomileage/app/repositories/bike_repository.dart';
import 'package:motomileage/app/repositories/fuel_repository.dart';
import 'package:motomileage/app/repositories/maintenance_repository.dart';
import 'package:motomileage/app/repositories/settings_repository.dart';
import 'package:motomileage/app/services/local_storage_service.dart';
import 'package:motomileage/app/theme/app_theme.dart';
import 'package:motomileage/app/views/home_view.dart';
import 'package:motomileage/app/views/fuel_entry_form_view.dart';
import 'package:motomileage/app/views/maintenance_form_view.dart';
import 'package:fl_chart/fl_chart.dart';

/// Regression test for the real Home screen. The unbounded-height `ListView`
/// previously crashed when a stretch Row was placed directly inside it.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await initializeDateFormatting();
    for (final family in ['Inter', 'Manrope']) {
      await (FontLoader(family)..addFont(
            rootBundle.load(
              'assets/fonts/${family.toLowerCase()}/$family-Variable.ttf',
            ),
          ))
          .load();
    }
  });

  setUp(() {
    Get.reset();
    final storage = _MemoryStorage();
    Get.put<LocalStorageService>(storage, permanent: true);

    final settings = SettingsController(_FakeSettingsRepository());
    Get.put(settings, permanent: true);
    final bike = BikeController(_FakeBikeRepository(), settings);
    Get.put(bike, permanent: true);
    final fuel = FuelController(_FakeFuelRepository(), bike, settings);
    Get.put(fuel, permanent: true);
    Get.put(
      MaintenanceController(_FakeMaintenanceRepository(), bike),
      permanent: true,
    );
    Get.put(DashboardController(fuel), permanent: true);
  });

  tearDown(() => Get.reset());

  Widget harness(Widget child, AppThemePreset preset) {
    return GetMaterialApp(
      theme: AppTheme.fromPreset(preset),
      home: Scaffold(body: child),
    );
  }

  Future<void> populate() async {
    final bikes = Get.find<BikeController>();
    bikes.bikes.assignAll([
      Bike(
        id: 'home-bike',
        name: 'Roadster',
        manufacturer: 'Honda',
        model: 'CB',
        distanceUnit: DistanceUnit.km,
        fuelUnit: FuelUnit.liters,
        createdAt: DateTime.now(),
      ),
    ]);
    await bikes.setActiveBike('home-bike');
    final fuel = Get.find<FuelController>();
    for (var i = 0; i < 4; i++) {
      await fuel.addEntry(
        odometer: 1000 + i * 200,
        fuelQuantity: 5 + i.toDouble(),
        totalCost: 30 + i.toDouble(),
        stationName: 'Central Fuel',
        date: DateTime.now().subtract(Duration(days: 4 - i)),
      );
    }
    await Get.find<MaintenanceController>().addEntry(
      type: MaintenanceType.oilChange,
      odometer: 1700,
      nextDueOdometer: 1800,
      date: DateTime.now(),
    );
  }

  testWidgets(
    'empty home guides bike setup and does not show fake efficiency',
    (tester) async {
      await tester.pumpWidget(harness(HomeView(), AppThemePreset.lavenderHaze));
      await tester.pumpAndSettle();
      expect(find.text('Add Your First Bike'), findsOneWidget);
      expect(find.text('—'), findsWidgets);
      expect(
        find.text('Add a bike to start tracking your rides.'),
        findsOneWidget,
      );
    },
  );

  testWidgets('due service is visible near the top and opens its record', (
    tester,
  ) async {
    await populate();
    final controller = Get.find<MaintenanceController>();
    controller.entries.assignAll([
      controller.entries.first.copyWith(nextDueOdometer: 1600),
    ]);
    await tester.pumpWidget(harness(HomeView(), AppThemePreset.lavenderHaze));
    await tester.pumpAndSettle();
    final alert = find.byKey(const ValueKey('home-maintenance-alert'));
    expect(alert, findsOneWidget);
    await tester.tap(alert);
    await tester.pumpAndSettle();
    expect(find.byType(MaintenanceFormView), findsOneWidget);
    expect(
      tester
          .widget<MaintenanceFormView>(find.byType(MaintenanceFormView))
          .entry!
          .id,
      controller.entries.first.id,
    );
    expect(find.byType(BackButton), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('latest refill opens the existing full-screen edit form', (
    tester,
  ) async {
    await populate();
    await tester.pumpWidget(harness(HomeView(), AppThemePreset.lavenderHaze));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Edit Fuel Entry'), 250);
    await Scrollable.ensureVisible(
      tester.element(find.text('Edit Fuel Entry')),
      alignment: 0.5,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit Fuel Entry'));
    await tester.pumpAndSettle();
    expect(find.byType(FuelEntryFormView), findsOneWidget);
    expect(
      tester
          .widget<FuelEntryFormView>(find.byType(FuelEntryFormView))
          .entry!
          .stationName,
      'Central Fuel',
    );
    expect(find.byType(BackButton), findsOneWidget);
    expect(find.byType(BottomSheet), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'populated home charts and service progress fit compact translated layouts',
    (tester) async {
      await populate();
      tester.view.physicalSize = const Size(320, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      for (final language in ['en', 'es', 'bn', 'zh', 'hi']) {
        for (final scale in [1.0, 2.0]) {
          await tester.pumpWidget(
            GetMaterialApp(
              locale: Locale(language),
              theme: AppTheme.fromPreset(
                scale == 1
                    ? AppThemePreset.lavenderBloom
                    : AppThemePreset.lavenderNight,
              ),
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: TextScaler.linear(scale)),
                child: child!,
              ),
              home: Scaffold(
                body: KeyedSubtree(key: UniqueKey(), child: HomeView()),
              ),
            ),
          );
          await tester.pumpAndSettle();
          final scroll = tester
              .state<ScrollableState>(find.byType(Scrollable).first)
              .position;
          var seenChart = false;
          for (var offset = 0.0; ; offset += 350) {
            scroll.jumpTo(offset.clamp(0, scroll.maxScrollExtent));
            await tester.pumpAndSettle();
            seenChart =
                seenChart || find.byType(LineChart).evaluate().isNotEmpty;
            expect(
              tester.takeException(),
              isNull,
              reason: '$language at $scale x, $offset',
            );
            if (offset >= scroll.maxScrollExtent) break;
          }
          expect(seenChart, isTrue);
        }
      }
    },
  );

  testWidgets('home renders without layout exceptions at 320 dp', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(harness(HomeView(), AppThemePreset.lavenderHaze));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('My Garage'), findsOneWidget);
  });

  testWidgets('home renders in every theme preset', (tester) async {
    for (final preset in AppThemePreset.values) {
      await tester.pumpWidget(harness(HomeView(), preset));
      await tester.pumpAndSettle();
      expect(
        tester.takeException(),
        isNull,
        reason: '${preset.name} home layout failed',
      );
    }
  });
}

class _MemoryStorage extends LocalStorageService {
  final Map<String, String> _store = {};

  @override
  String? getString(String key) => _store[key];

  @override
  Future<void> setString(String key, String value) async {
    _store[key] = value;
  }

  @override
  Future<void> clear() async {
    _store.clear();
  }
}

class _FakeSettingsRepository extends SettingsRepository {
  _FakeSettingsRepository() : super(_MemoryStorage());

  @override
  AppSettings loadSettings() => AppSettings.defaults;

  @override
  Future<void> saveSettings(AppSettings settings) async {}
}

class _FakeBikeRepository extends BikeRepository {
  _FakeBikeRepository() : super(_MemoryStorage());

  @override
  List<Bike> loadBikes() => [];

  @override
  String? getActiveBikeId() => null;

  @override
  Future<void> saveBikes(List<Bike> bikes) async {}

  @override
  Future<void> setActiveBikeId(String? bikeId) async {}
}

class _FakeFuelRepository extends FuelRepository {
  _FakeFuelRepository() : super(_MemoryStorage());

  @override
  List<FuelLogEntry> loadFuelLogs(String bikeId) => [];

  @override
  Future<void> saveFuelLogs(String bikeId, List<FuelLogEntry> entries) async {}
}

class _FakeMaintenanceRepository extends MaintenanceRepository {
  _FakeMaintenanceRepository() : super(_MemoryStorage());

  @override
  List<MaintenanceEntry> loadEntries(String bikeId) => [];

  @override
  Future<void> saveEntries(
    String bikeId,
    List<MaintenanceEntry> entries,
  ) async {}
}
