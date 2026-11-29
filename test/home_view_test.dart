import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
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

/// Regression test for the real Home screen. The unbounded-height `ListView`
/// previously crashed when a stretch Row was placed directly inside it.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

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
