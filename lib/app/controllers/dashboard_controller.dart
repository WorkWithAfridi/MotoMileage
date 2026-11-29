import 'package:fl_chart/fl_chart.dart';
import 'package:get/get.dart';

import '../models/fuel_log_entry.dart';
import '../models/home_overview.dart';
import '../models/maintenance_entry.dart';
import 'fuel_controller.dart';

class DashboardController extends GetxController {
  DashboardController(this._fuelController);

  final FuelController _fuelController;

  List<FuelLogEntry> get _entries => _fuelController.entries;

  /// Home uses calendar months and only records up to [asOf]. The explicit
  /// clock also makes month boundaries deterministic in tests.
  HomeOverview homeOverview({
    required Iterable<MaintenanceEntry> maintenance,
    DateTime? asOf,
  }) {
    final now = asOf ?? DateTime.now();
    final bikeId = _fuelController.activeBikeId;
    final fuel =
        _entries
            .where(
              (entry) => entry.bikeId == bikeId && !entry.date.isAfter(now),
            )
            .toList()
          ..sort((a, b) {
            final date = a.date.compareTo(b.date);
            return date != 0 ? date : a.odometer.compareTo(b.odometer);
          });
    final services = maintenance
        .where((entry) => entry.bikeId == bikeId && !entry.date.isAfter(now))
        .toList();
    final month = DateTime(now.year, now.month);
    final monthEntries = fuel.where((entry) => !entry.date.isBefore(month));
    bool positive(double? value) =>
        value != null && value.isFinite && value > 0;
    final validMileage = fuel
        .where((entry) => positive(entry.mileage))
        .toList();
    final validTrips = monthEntries.where(
      (entry) => positive(entry.tripDistance),
    );
    final distance = validTrips.fold(
      0.0,
      (sum, entry) => sum + entry.tripDistance!,
    );
    // Match numerator and denominator: the baseline purchase has no trip.
    final tripCost = validTrips.fold(
      0.0,
      (sum, entry) => sum + entry.totalCost,
    );
    final spending = List.generate(6, (index) {
      final start = DateTime(now.year, now.month - 5 + index);
      final end = DateTime(start.year, start.month + 1);
      return MonthlyFuelSpend(
        month: start,
        cost: fuel
            .where(
              (entry) =>
                  !entry.date.isBefore(start) && entry.date.isBefore(end),
            )
            .fold(0.0, (sum, entry) => sum + entry.totalCost),
      );
    });
    final readings = [
      ...fuel.map((entry) => entry.odometer),
      ...services.map((entry) => entry.odometer),
    ].where((reading) => reading.isFinite && reading >= 0);
    final odometer = readings.isEmpty
        ? null
        : readings.reduce((a, b) => a > b ? a : b);
    final scheduled =
        services.where((entry) => entry.nextDueOdometer != null).toList()
          ..sort((a, b) => a.nextDueOdometer!.compareTo(b.nextDueOdometer!));
    return HomeOverview(
      month: month,
      monthCost: monthEntries.fold(0.0, (sum, entry) => sum + entry.totalCost),
      monthFuel: monthEntries.fold(
        0.0,
        (sum, entry) => sum + entry.fuelQuantity,
      ),
      monthDistance: distance,
      monthRefills: monthEntries.length,
      monthCostPerDistance: distance > 0 ? tripCost / distance : null,
      monthlySpending: List.unmodifiable(spending),
      mileageTrend: List.unmodifiable(
        validMileage.skip(
          validMileage.length > 8 ? validMileage.length - 8 : 0,
        ),
      ),
      validMileageCount: validMileage.length,
      averageMileage: validMileage.isEmpty
          ? null
          : validMileage.fold(0.0, (sum, entry) => sum + entry.mileage!) /
                validMileage.length,
      totalDistance: fuel
          .where((entry) => positive(entry.tripDistance))
          .fold(0.0, (sum, entry) => sum + entry.tripDistance!),
      refillCount: fuel.length,
      latestRefill: fuel.isEmpty ? null : fuel.last,
      currentOdometer: odometer,
      maintenance: List.unmodifiable(scheduled.take(3)),
      dueCount: odometer == null
          ? 0
          : scheduled
                .where((entry) => entry.nextDueOdometer! <= odometer)
                .length,
    );
  }

  double get averageMileage {
    final values = _entries
        .map((entry) => entry.mileage)
        .whereType<double>()
        .where((value) => value > 0)
        .toList();

    if (values.isEmpty) {
      return 0;
    }

    final total = values.fold(0.0, (sum, value) => sum + value);
    return total / values.length;
  }

  double get totalDistance {
    final values = _entries
        .map((entry) => entry.tripDistance)
        .whereType<double>()
        .where((value) => value > 0)
        .toList();
    return values.fold(0.0, (sum, value) => sum + value);
  }

  double get totalFuelConsumed {
    return _entries.fold(0.0, (sum, entry) => sum + entry.fuelQuantity);
  }

  double get totalFuelCost {
    return _entries.fold(0.0, (sum, entry) => sum + entry.totalCost);
  }

  double get thisMonthExpense => _fuelController.thisMonthExpense;

  int get totalRefills => _entries.length;

  double get averageRefillCost {
    if (_entries.isEmpty) {
      return 0;
    }
    return totalFuelCost / _entries.length;
  }

  double get averageTripDistance {
    final values = _entries
        .map((entry) => entry.tripDistance)
        .whereType<double>()
        .where((value) => value > 0)
        .toList();
    if (values.isEmpty) {
      return 0;
    }
    return values.fold(0.0, (sum, value) => sum + value) / values.length;
  }

  double get averageCostPerDistance {
    final values = _entries
        .map((entry) => entry.costPerDistance)
        .whereType<double>()
        .where((value) => value > 0)
        .toList();
    if (values.isEmpty) {
      return 0;
    }
    return values.fold(0.0, (sum, value) => sum + value) / values.length;
  }

  double get latestMileage {
    final latest = [..._entries]..sort((a, b) => b.date.compareTo(a.date));
    return latest
            .firstWhereOrNull((entry) => (entry.mileage ?? 0) > 0)
            ?.mileage ??
        0;
  }

  double get last30DaysExpense {
    final now = DateTime.now();
    final from = now.subtract(const Duration(days: 30));
    return _entries
        .where((entry) => entry.date.isAfter(from))
        .fold(0.0, (sum, entry) => sum + entry.totalCost);
  }

  double get previous30DaysExpense {
    final now = DateTime.now();
    final recentFrom = now.subtract(const Duration(days: 30));
    final olderFrom = now.subtract(const Duration(days: 60));
    return _entries
        .where(
          (entry) =>
              entry.date.isAfter(olderFrom) && entry.date.isBefore(recentFrom),
        )
        .fold(0.0, (sum, entry) => sum + entry.totalCost);
  }

  double get last30DaysExpenseChangePercent {
    final previous = previous30DaysExpense;
    if (previous <= 0) {
      return 0;
    }
    return ((last30DaysExpense - previous) / previous) * 100;
  }

  double get bestMileage {
    final values = _entries
        .map((entry) => entry.mileage)
        .whereType<double>()
        .where((value) => value > 0)
        .toList();

    if (values.isEmpty) {
      return 0;
    }

    return values.reduce((a, b) => a > b ? a : b);
  }

  double get worstMileage {
    final values = _entries
        .map((entry) => entry.mileage)
        .whereType<double>()
        .where((value) => value > 0)
        .toList();

    if (values.isEmpty) {
      return 0;
    }

    return values.reduce((a, b) => a < b ? a : b);
  }

  List<FlSpot> mileageTrendSpots() {
    final mileageEntries = _entries
        .where((entry) => entry.mileage != null && entry.mileage! > 0)
        .toList();

    return List<FlSpot>.generate(
      mileageEntries.length,
      (index) => FlSpot(index.toDouble(), mileageEntries[index].mileage!),
    );
  }

  List<BarChartGroupData> monthlyExpenseBars() {
    final grouped = <int, double>{};

    for (final entry in _entries) {
      final key = (entry.date.year * 100) + entry.date.month;
      grouped[key] = (grouped[key] ?? 0) + entry.totalCost;
    }

    final sortedKeys = grouped.keys.toList()..sort();

    return List<BarChartGroupData>.generate(sortedKeys.length, (index) {
      final key = sortedKeys[index];
      return BarChartGroupData(
        x: index,
        barRods: [BarChartRodData(toY: grouped[key] ?? 0)],
      );
    });
  }
}
