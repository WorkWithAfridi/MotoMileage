import 'package:get/get.dart';

import '../calculations/fuel_math.dart';
import '../calculations/milestones.dart';
import '../calculations/service_plan.dart';
import '../models/bike_document.dart';
import '../models/bike_note.dart';
import '../models/expense.dart';
import '../models/fuel_log_entry.dart';
import '../models/maintenance_entry.dart';
import '../models/month_recap.dart';
import '../models/timeline_item.dart';
import 'bike_controller.dart';
import 'fuel_controller.dart';
import 'maintenance_controller.dart';
import 'records_controller.dart';

typedef MonthAmount = ({DateTime month, double amount});

enum CostKind { fuel, service, other }

/// A named share of the money spent. [label] is a translation key.
typedef SpendingShare = ({CostKind kind, String label, double amount});

/// Every figure the screens, notifications and widgets show about the active
/// bike. It owns no data: each getter derives from the record controllers, so
/// reading one inside `Obx` keeps the screen current.
class DashboardController extends GetxController {
  DashboardController({
    required BikeController bikes,
    required FuelController fuel,
    required MaintenanceController maintenance,
    required RecordsController records,
    DateTime Function()? clock,
  }) : _bikes = bikes,
       _fuel = fuel,
       _maintenance = maintenance,
       _records = records,
       _clock = clock ?? DateTime.now;

  final BikeController _bikes;
  final FuelController _fuel;
  final MaintenanceController _maintenance;
  final RecordsController _records;
  final DateTime Function() _clock;

  DateTime get now => _clock();

  // ------------------------------------------------------------- odometer

  static List<OdometerReading> readingsOf({
    required Iterable<FuelLogEntry> fuel,
    required Iterable<MaintenanceEntry> services,
    required Iterable<BikeNote> notes,
  }) => [
    for (final item in fuel) (date: item.date, odometer: item.odometer),
    for (final item in services) (date: item.date, odometer: item.odometer),
    for (final item in notes)
      if (item.odometer != null) (date: item.date, odometer: item.odometer!),
  ].where((item) => item.odometer.isFinite && item.odometer >= 0).toList();

  List<OdometerReading> get readings => readingsOf(
    fuel: _fuel.entries,
    services: _maintenance.entries,
    notes: _records.notes,
  );

  static OdometerReading? latestOf(Iterable<OdometerReading> readings) =>
      readings.isEmpty
      ? null
      : readings.reduce((a, b) => b.odometer > a.odometer ? b : a);

  /// The highest reading from any record: the one odometer every screen uses.
  OdometerReading? get latestReading => latestOf(readings);

  double? get odometer => latestReading?.odometer;

  double? get dailyDistance => FuelMath.dailyDistance(readings);

  double get trackedDistance {
    final all = readings;
    if (all.isEmpty) return 0;
    final first = all.reduce((a, b) => b.odometer < a.odometer ? b : a);
    return latestOf(all)!.odometer - first.odometer;
  }

  // ---------------------------------------------------------------- fuel

  List<TankSegment> get segments => FuelMath.segments(_fuel.entries);

  double? get averageMileage => FuelMath.averageMileage(segments);

  double? get fuelCostPerDistance => FuelMath.costPerDistance(segments);

  TankSegment? get bestTank {
    final all = segments;
    return all.isEmpty
        ? null
        : all.reduce((a, b) => b.mileage > a.mileage ? b : a);
  }

  bool get mileageDropped => FuelMath.mileageDropped(segments);

  FuelLogEntry? get latestRefuel =>
      _fuel.entries.isEmpty ? null : FuelMath.sorted(_fuel.entries).last;

  RangeEstimate? get range => FuelMath.range(
    entries: _fuel.entries,
    readings: readings,
    tankCapacity: _bikes.activeBike?.tankCapacity,
    now: now,
  );

  // ------------------------------------------------------------- service

  List<ServiceStatus> get services => ServicePlan.build(
    entries: _maintenance.entries,
    schedules: _maintenance.schedules,
    odometer: odometer,
    now: now,
  );

  List<BikeDocument> get documentsNeedingAttention => _records.documents
      .where((item) => item.daysLeft(now) <= item.reminderDays)
      .toList();

  // --------------------------------------------------------------- money

  double get fuelCost =>
      _fuel.entries.fold(0.0, (sum, item) => sum + item.totalCost);

  double get serviceCost =>
      _maintenance.entries.fold(0.0, (sum, item) => sum + (item.cost ?? 0));

  double get otherCost =>
      _records.expenses.fold(0.0, (sum, item) => sum + item.amount);

  /// Fuel plus everything else, per unit of tracked distance. Null until
  /// fuel cost is measurable and something besides fuel was recorded.
  double? get trueCostPerDistance {
    final fuel = fuelCostPerDistance;
    final distance = trackedDistance;
    final other = serviceCost + otherCost;
    if (fuel == null || distance <= 0 || other <= 0) return null;
    return fuel + other / distance;
  }

  List<SpendingShare> get spending {
    final categories = <String, double>{};
    for (final Expense item in _records.expenses) {
      final label = item.category.label;
      categories[label] = (categories[label] ?? 0) + item.amount;
    }
    final shares = <SpendingShare>[
      (kind: CostKind.fuel, label: 'Fuel', amount: fuelCost),
      (kind: CostKind.service, label: 'Service', amount: serviceCost),
      for (final item in categories.entries)
        (kind: CostKind.other, label: item.key, amount: item.value),
    ].where((item) => item.amount > 0).toList();
    return shares..sort((a, b) => b.amount.compareTo(a.amount));
  }

  /// Fuel cost of the last [count] calendar months, oldest first.
  List<MonthAmount> fuelByMonth([int count = 6]) => [
    for (var i = count - 1; i >= 0; i--)
      () {
        final month = DateTime(now.year, now.month - i);
        return (
          month: month,
          amount: _fuel.entries
              .where((item) => _inMonth(item.date, month))
              .fold(0.0, (sum, item) => sum + item.totalCost),
        );
      }(),
  ];

  // -------------------------------------------------------------- months

  static bool _inMonth(DateTime date, DateTime month) =>
      date.year == month.year && date.month == month.month;

  /// Distance between the last reading before the month (or the first one in
  /// it) and the highest reading inside it.
  double distanceIn(DateTime month) {
    final start = DateTime(month.year, month.month);
    final all = readings;
    final inside = all.where((item) => _inMonth(item.date, month)).toList();
    if (inside.isEmpty) return 0;
    final before = all.where((item) => item.date.isBefore(start)).toList();
    final end = latestOf(inside)!.odometer;
    final from = before.isNotEmpty
        ? latestOf(before)!.odometer
        : inside.reduce((a, b) => b.odometer < a.odometer ? b : a).odometer;
    return end > from ? end - from : 0;
  }

  /// Days of [month] with any record. These are logs, not rides.
  Set<int> loggedDays(DateTime month) => {
    for (final item in timeline)
      if (_inMonth(item.date, month)) item.date.day,
  };

  MonthRecap recap(DateTime month) {
    final fuel = _fuel.entries.where((item) => _inMonth(item.date, month));
    final work = _maintenance.entries.where(
      (item) => _inMonth(item.date, month),
    );
    final other = _records.expenses.where((item) => _inMonth(item.date, month));
    return MonthRecap(
      month: DateTime(month.year, month.month),
      distance: distanceIn(month),
      fuelCost: fuel.fold(0.0, (sum, item) => sum + item.totalCost),
      otherCost:
          work.fold(0.0, (sum, item) => sum + (item.cost ?? 0)) +
          other.fold(0.0, (sum, item) => sum + item.amount),
      mileage: FuelMath.averageMileage(
        segments.where((item) => _inMonth(item.entry.date, month)),
      ),
      refuels: fuel.length,
      services: work.length,
      loggedDays: loggedDays(month),
    );
  }

  /// The month whose totals are worth showing: this one, or the last one
  /// until this month has a distance or a refuel to count.
  MonthRecap get currentFigures {
    final current = recap(now);
    if (current.hasFigures) return current;
    final last = recap(DateTime(now.year, now.month - 1));
    return last.hasFigures ? last : current;
  }

  /// This month, or the last one while this month has no records yet.
  DateTime get recapMonth {
    final month = DateTime(now.year, now.month);
    return loggedDays(month).isEmpty
        ? DateTime(month.year, month.month - 1)
        : month;
  }

  // ------------------------------------------------------------ timeline

  /// Every record, newest first.
  List<TimelineItem> get timeline {
    double reading(TimelineItem item) => switch (item) {
      FuelItem(:final entry) => entry.odometer,
      ServiceItem(:final entry) => entry.odometer,
      NoteItem(:final note) => note.odometer ?? -1,
      ExpenseItem() => -1,
    };
    return [
      ..._fuel.entries.map(FuelItem.new),
      ..._maintenance.entries.map(ServiceItem.new),
      ..._records.expenses.map(ExpenseItem.new),
      ..._records.notes.map(NoteItem.new),
    ]..sort((a, b) {
      final byDate = b.date.compareTo(a.date);
      return byDate != 0 ? byDate : reading(b).compareTo(reading(a));
    });
  }

  // ---------------------------------------------------------- milestones

  List<Milestone> get milestones =>
      Milestones.reached(readings: readings, fuel: _fuel.entries, now: now);
}
