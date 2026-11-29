import 'package:flutter_test/flutter_test.dart';
import 'package:motomileage/app/controllers/bike_controller.dart';
import 'package:motomileage/app/controllers/fuel_controller.dart';
import 'package:motomileage/app/controllers/settings_controller.dart';
import 'package:motomileage/app/models/app_settings.dart';
import 'package:motomileage/app/models/bike.dart';
import 'package:motomileage/app/models/fuel_log_entry.dart';
import 'package:motomileage/app/repositories/bike_repository.dart';
import 'package:motomileage/app/repositories/fuel_repository.dart';
import 'package:motomileage/app/repositories/settings_repository.dart';
import 'package:motomileage/app/services/local_storage_service.dart';

/// Regression coverage for the immutable fuel recalculation chain.
void main() {
  late FuelController controller;
  late _FakeFuelRepository repository;

  final firstDate = DateTime(2026, 1, 1);
  final secondDate = DateTime(2026, 2, 1);
  final thirdDate = DateTime(2026, 3, 1);

  setUp(() {
    final settings = SettingsController(_FakeSettingsRepository());
    final bikeController = BikeController(_FakeBikeRepository(), settings);
    bikeController.activeBikeId.value = 'bike_test';
    repository = _FakeFuelRepository();
    controller = FuelController(repository, bikeController, settings);
  });

  test('first entry has no trip, mileage or cost-per-distance', () async {
    await controller.addEntry(
      odometer: 100,
      fuelQuantity: 10,
      totalCost: 50,
      date: firstDate,
    );

    final entry = controller.entries.single;
    expect(entry.tripDistance, isNull);
    expect(entry.mileage, isNull);
    expect(entry.costPerDistance, isNull);
    expect(entry.pricePerUnit, 5.0);
  });

  test(
    'chain uses chronological order and the previously recalculated odo',
    () async {
      // Added out of order on purpose; recalculation must sort by date.
      await controller.addEntry(
        odometer: 250,
        fuelQuantity: 15,
        totalCost: 75,
        date: thirdDate,
      );
      await controller.addEntry(
        odometer: 100,
        fuelQuantity: 10,
        totalCost: 50,
        date: firstDate,
      );
      await controller.addEntry(
        odometer: 200,
        fuelQuantity: 12,
        totalCost: 60,
        date: secondDate,
      );

      final byDate = [...controller.entries]
        ..sort((a, b) => a.date.compareTo(b.date));
      expect(byDate.map((e) => e.odometer), [100, 200, 250]);
      expect(byDate.first.tripDistance, isNull);
      expect(byDate[1].tripDistance, 100.0);
      expect(byDate[1].mileage, closeTo(100 / 12, 1e-9));
      expect(byDate[1].costPerDistance, closeTo(0.6, 1e-9));
      expect(byDate[2].tripDistance, 50.0);
      expect(byDate[2].mileage, closeTo(50 / 15, 1e-9));
      expect(byDate[2].costPerDistance, closeTo(1.5, 1e-9));
      expect(byDate.every((entry) => entry.pricePerUnit == 5.0), isTrue);
    },
  );

  test('invalid trip clears derived values but keeps price per unit', () async {
    await controller.addEntry(
      odometer: 300,
      fuelQuantity: 10,
      totalCost: 50,
      date: firstDate,
    );
    await controller.addEntry(
      odometer: 280,
      fuelQuantity: 20,
      totalCost: 80,
      date: secondDate,
    );

    final invalid = controller.entries.last;
    expect(invalid.tripDistance, isNull);
    expect(invalid.mileage, isNull);
    expect(invalid.costPerDistance, isNull);
    expect(invalid.pricePerUnit, 4.0);
  });

  test('zero fuel quantity leaves mileage and price per unit null', () async {
    await controller.addEntry(
      odometer: 100,
      fuelQuantity: 10,
      totalCost: 50,
      date: firstDate,
    );
    await controller.addEntry(
      odometer: 200,
      fuelQuantity: 0,
      totalCost: 0,
      date: secondDate,
    );

    final second = controller.entries.last;
    expect(second.tripDistance, 100.0);
    expect(second.mileage, isNull);
    expect(second.pricePerUnit, isNull);
    expect(second.costPerDistance, 0.0);
  });

  test('deleting an entry recalculates the remaining chain', () async {
    await controller.addEntry(
      odometer: 100,
      fuelQuantity: 10,
      totalCost: 50,
      date: firstDate,
    );
    await controller.addEntry(
      odometer: 200,
      fuelQuantity: 10,
      totalCost: 60,
      date: secondDate,
    );
    await controller.addEntry(
      odometer: 350,
      fuelQuantity: 10,
      totalCost: 70,
      date: thirdDate,
    );

    final middle = controller.entries[1];
    await controller.deleteEntry(middle.id);

    expect(controller.entries.length, 2);
    expect(controller.entries.first.tripDistance, isNull);
    expect(controller.entries.last.tripDistance, 250.0);
    expect(controller.entries.last.mileage, closeTo(25.0, 1e-9));
    expect(repository.savedEntries.length, 2);
  });
}

class _UnusedStorage extends LocalStorageService {}

class _FakeFuelRepository extends FuelRepository {
  _FakeFuelRepository() : super(_UnusedStorage());

  List<FuelLogEntry> savedEntries = [];

  @override
  List<FuelLogEntry> loadFuelLogs(String bikeId) => [];

  @override
  Future<void> saveFuelLogs(String bikeId, List<FuelLogEntry> entries) async {
    savedEntries = List<FuelLogEntry>.from(entries);
  }
}

class _FakeBikeRepository extends BikeRepository {
  _FakeBikeRepository() : super(_UnusedStorage());

  @override
  List<Bike> loadBikes() => [];

  @override
  String? getActiveBikeId() => null;

  @override
  Future<void> saveBikes(List<Bike> bikes) async {}

  @override
  Future<void> setActiveBikeId(String? bikeId) async {}
}

class _FakeSettingsRepository extends SettingsRepository {
  _FakeSettingsRepository() : super(_UnusedStorage());

  @override
  AppSettings loadSettings() => AppSettings.defaults;

  @override
  Future<void> saveSettings(AppSettings settings) async {}
}
