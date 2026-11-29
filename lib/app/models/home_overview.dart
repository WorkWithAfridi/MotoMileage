import 'fuel_log_entry.dart';
import 'maintenance_entry.dart';

/// A read-only snapshot derived from the active bike's local records.
class HomeOverview {
  const HomeOverview({
    required this.month,
    required this.monthCost,
    required this.monthFuel,
    required this.monthDistance,
    required this.monthRefills,
    required this.monthCostPerDistance,
    required this.monthlySpending,
    required this.mileageTrend,
    required this.validMileageCount,
    required this.averageMileage,
    required this.totalDistance,
    required this.refillCount,
    required this.latestRefill,
    required this.currentOdometer,
    required this.maintenance,
    required this.dueCount,
  });

  final DateTime month;
  final double monthCost;
  final double monthFuel;
  final double monthDistance;
  final int monthRefills;
  final double? monthCostPerDistance;
  final List<MonthlyFuelSpend> monthlySpending;
  final List<FuelLogEntry> mileageTrend;
  final int validMileageCount;
  final double? averageMileage;
  final double totalDistance;
  final int refillCount;
  final FuelLogEntry? latestRefill;
  final double? currentOdometer;
  final List<MaintenanceEntry> maintenance;
  final int dueCount;

  double? get mileageChangePercent {
    if (mileageTrend.length < 2) return null;
    final previous = mileageTrend[mileageTrend.length - 2].mileage!;
    return (mileageTrend.last.mileage! - previous) / previous * 100;
  }
}

class MonthlyFuelSpend {
  const MonthlyFuelSpend({required this.month, required this.cost});

  final DateTime month;
  final double cost;
}
