import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:motomileage/app/bindings/initial_binding.dart';
import 'package:motomileage/app/constants.dart';
import 'package:motomileage/app/controllers/bike_controller.dart';
import 'package:motomileage/app/controllers/dashboard_controller.dart';
import 'package:motomileage/app/controllers/fuel_controller.dart';
import 'package:motomileage/app/controllers/maintenance_controller.dart';
import 'package:motomileage/app/models/fuel_log_entry.dart';
import 'package:motomileage/app/models/maintenance_entry.dart';
import 'package:motomileage/app/services/local_storage_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final now = DateTime(2026, 1, 15, 12);
  late DashboardController dashboard;
  late FuelController fuel;
  late MaintenanceController maintenance;
  late BikeController bikes;

  setUp(() {
    Get.reset();
    Get.put<LocalStorageService>(MemoryStorage(), permanent: true);
    InitialBinding().dependencies();
    bikes = Get.find<BikeController>();
    bikes.activeBikeId.value = 'a';
    fuel = Get.find<FuelController>();
    maintenance = Get.find<MaintenanceController>();
    dashboard = Get.find<DashboardController>();
  });
  tearDown(() => Get.reset());

  FuelLogEntry entry(
    String id,
    DateTime date, {
    String bike = 'a',
    double cost = 20,
    double? trip,
    double? mileage,
    double odometer = 1000,
  }) => FuelLogEntry(
    id: id,
    bikeId: bike,
    date: date,
    odometer: odometer,
    fuelQuantity: 5,
    totalCost: cost,
    tripDistance: trip,
    mileage: mileage,
  );

  test('empty overview has unknown efficiency and six zero-filled months', () {
    final result = dashboard.homeOverview(maintenance: [], asOf: now);
    expect(result.averageMileage, isNull);
    expect(result.monthCostPerDistance, isNull);
    expect(result.currentOdometer, isNull);
    expect(result.mileageChangePercent, isNull);
    expect(result.latestRefill, isNull);
    expect(result.monthlySpending.map((e) => e.month), [
      for (var m = 8; m <= 13; m++) DateTime(2025, m),
    ]);
    expect(result.monthlySpending.map((e) => e.cost), everyElement(0));
  });

  test(
    'calendar totals include baseline purchase but trip cost excludes it',
    () {
      fuel.entries.assignAll([
        entry('baseline', DateTime(2026), cost: 100),
        entry('trip', DateTime(2026, 1, 2), cost: 30, trip: 200, mileage: 40),
        entry('invalid', DateTime(2026, 1, 3), cost: 25),
        entry('previous', DateTime(2025, 12, 31, 23, 59), cost: 10),
        entry('future', DateTime(2026, 1, 16), cost: 999),
        entry('other', DateTime(2026, 1, 4), bike: 'b', cost: 999),
      ]);
      final result = dashboard.homeOverview(maintenance: [], asOf: now);
      expect(result.monthCost, 155);
      expect(result.monthFuel, 15);
      expect(result.monthRefills, 3);
      expect(result.monthDistance, 200);
      expect(result.monthCostPerDistance, .15);
      expect(result.monthlySpending[4].cost, 10);
      expect(result.monthlySpending.last.cost, 155);
      expect(result.latestRefill!.id, 'invalid');
      expect(result.refillCount, 4);
      expect(result.averageMileage, 40);
    },
  );

  test('trend uses last eight valid readings in date and odometer order', () {
    fuel.entries.assignAll([
      for (var i = 10; i >= 1; i--)
        entry('$i', DateTime(2026, 1, i), mileage: i.toDouble()),
      entry('zero', DateTime(2026, 1, 11), mileage: 0),
      entry('nan', DateTime(2026, 1, 12), mileage: double.nan),
      entry('infinite', DateTime(2026, 1, 13), mileage: double.infinity),
    ]);
    var result = dashboard.homeOverview(maintenance: [], asOf: now);
    expect(result.validMileageCount, 10);
    expect(result.mileageTrend.map((e) => e.id), [
      '3',
      '4',
      '5',
      '6',
      '7',
      '8',
      '9',
      '10',
    ]);
    expect(result.mileageChangePercent, closeTo(100 / 9, 0.001));
    fuel.entries.assignAll([
      entry('higher', now, odometer: 1200, mileage: 50),
      entry('lower', now, odometer: 1000, mileage: 40),
    ]);
    result = dashboard.homeOverview(maintenance: [], asOf: now);
    expect(result.latestRefill!.id, 'higher');
    expect(result.mileageChangePercent, 25);
  });

  test('service readings update odometer and order due and upcoming work', () {
    fuel.entries.add(entry('fuel', DateTime(2026), odometer: 1100));
    MaintenanceEntry service(
      String id,
      double odo,
      double? due, {
      String bike = 'a',
      DateTime? date,
    }) => MaintenanceEntry(
      id: id,
      bikeId: bike,
      type: MaintenanceType.oilChange,
      odometer: odo,
      date: date ?? now,
      nextDueOdometer: due,
    );
    maintenance.entries.assignAll([
      service('upcoming', 1000, 1500),
      service('overdue', 1000, 1200),
      service('due', 1300, 1300),
      service('later', 900, 2000),
      service('no reminder', 1000, null),
      service('other', 9000, 9001, bike: 'b'),
      service('future', 9999, 10000, date: DateTime(2027)),
    ]);
    final result = dashboard.homeOverview(
      maintenance: maintenance.entries,
      asOf: now,
    );
    expect(result.currentOdometer, 1300);
    expect(result.dueCount, 2);
    expect(result.maintenance.map((e) => e.id), ['overdue', 'due', 'upcoming']);
  });

  test('overview follows add, edit, delete and bike changes', () async {
    await fuel.addEntry(
      odometer: 1000,
      fuelQuantity: 5,
      totalCost: 20,
      date: DateTime(2026),
    );
    await fuel.addEntry(
      odometer: 1200,
      fuelQuantity: 5,
      totalCost: 25,
      date: DateTime(2026, 1, 2),
    );
    expect(
      dashboard.homeOverview(maintenance: [], asOf: now).averageMileage,
      40,
    );
    final id = fuel.entries.last.id;
    await fuel.updateEntry(
      id: id,
      odometer: 1250,
      fuelQuantity: 5,
      totalCost: 25,
      date: DateTime(2026, 1, 2),
    );
    expect(
      dashboard.homeOverview(maintenance: [], asOf: now).averageMileage,
      50,
    );
    await fuel.deleteEntry(id);
    expect(
      dashboard.homeOverview(maintenance: [], asOf: now).averageMileage,
      isNull,
    );
    bikes.activeBikeId.value = 'b';
    expect(dashboard.homeOverview(maintenance: [], asOf: now).refillCount, 0);
    bikes.activeBikeId.value = 'a';
    expect(dashboard.homeOverview(maintenance: [], asOf: now).refillCount, 1);
  });
}

class MemoryStorage extends LocalStorageService {
  final _values = <String, String>{};
  @override
  String? getString(String key) => _values[key];
  @override
  Future<void> setString(String key, String value) async {
    _values[key] = value;
  }

  @override
  Future<void> remove(String key) async {
    _values.remove(key);
  }
}
