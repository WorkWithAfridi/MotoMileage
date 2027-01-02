/// The facts shown on the shareable month image.
class MonthRecap {
  const MonthRecap({
    required this.month,
    required this.distance,
    required this.fuelCost,
    required this.otherCost,
    required this.mileage,
    required this.refuels,
    required this.services,
    required this.loggedDays,
  });

  final DateTime month;
  final double distance;
  final double fuelCost;
  final double otherCost;
  final double? mileage;
  final int refuels;
  final int services;
  final Set<int> loggedDays;

  /// Whether distance, fuel cost or refuels have anything to show.
  bool get hasFigures => distance > 0 || fuelCost > 0 || refuels > 0;

  bool get isEmpty => loggedDays.isEmpty;
}
