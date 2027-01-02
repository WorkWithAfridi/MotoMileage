import '../models/fuel_log_entry.dart';

/// The stretch between two full tanks: the only distance whose fuel use is
/// actually known.
class TankSegment {
  const TankSegment({
    required this.entry,
    required this.distance,
    required this.fuel,
    required this.cost,
  });

  /// The full tank that closes the stretch.
  final FuelLogEntry entry;
  final double distance;
  final double fuel;
  final double cost;

  double get mileage => distance / fuel;
}

/// Distance still in the tank, projected from the last full tank.
class RangeEstimate {
  const RangeEstimate({
    required this.distanceLeft,
    required this.fraction,
    required this.dailyDistance,
  });

  final double distanceLeft;

  /// Share of the tank still filled, 0–1.
  final double fraction;
  final double dailyDistance;
}

/// A dated odometer reading from any kind of record.
typedef OdometerReading = ({DateTime date, double odometer});

abstract final class FuelMath {
  static List<FuelLogEntry> sorted(Iterable<FuelLogEntry> entries) =>
      [...entries]..sort((a, b) {
        final byDate = a.date.compareTo(b.date);
        return byDate != 0 ? byDate : a.odometer.compareTo(b.odometer);
      });

  /// Fills in the derived fields. Mileage and cost per distance appear only on
  /// an entry that closes a measured stretch between two full tanks.
  static List<FuelLogEntry> withDerived(Iterable<FuelLogEntry> entries) {
    final ordered = sorted(entries);
    final closing = {
      for (final segment in segments(ordered)) segment.entry.id: segment,
    };
    return [
      for (var i = 0; i < ordered.length; i++)
        () {
          final current = ordered[i];
          final trip = i == 0
              ? 0.0
              : current.odometer - ordered[i - 1].odometer;
          final price = current.fuelQuantity > 0
              ? current.totalCost / current.fuelQuantity
              : null;
          final segment = closing[current.id];
          return current.copyWith(
            tripDistance: trip,
            clearTripDistance: trip <= 0,
            pricePerUnit: price,
            clearPricePerUnit: price == null,
            mileage: segment?.mileage,
            clearMileage: segment == null,
            costPerDistance: segment == null
                ? null
                : segment.cost / segment.distance,
            clearCostPerDistance: segment == null,
          );
        }(),
    ];
  }

  static List<TankSegment> segments(Iterable<FuelLogEntry> entries) {
    final result = <TankSegment>[];
    FuelLogEntry? start;
    var fuel = 0.0;
    var cost = 0.0;
    var broken = false;
    for (final entry in sorted(entries)) {
      fuel += entry.fuelQuantity;
      cost += entry.totalCost;
      broken = broken || entry.missedPrevious;
      if (!entry.isFullTank) continue;
      if (start != null && !broken) {
        final distance = entry.odometer - start.odometer;
        if (distance > 0 && fuel > 0) {
          result.add(
            TankSegment(
              entry: entry,
              distance: distance,
              fuel: fuel,
              cost: cost,
            ),
          );
        }
      }
      start = entry;
      fuel = 0;
      cost = 0;
      broken = false;
    }
    return result;
  }

  /// Total distance over total fuel. Averaging each tank's figure instead
  /// would let a short top-up count as much as a long tour.
  static double? averageMileage(Iterable<TankSegment> segments) {
    final distance = segments.fold(0.0, (sum, item) => sum + item.distance);
    final fuel = segments.fold(0.0, (sum, item) => sum + item.fuel);
    return distance > 0 && fuel > 0 ? distance / fuel : null;
  }

  static double? costPerDistance(Iterable<TankSegment> segments) {
    final distance = segments.fold(0.0, (sum, item) => sum + item.distance);
    final cost = segments.fold(0.0, (sum, item) => sum + item.cost);
    return distance > 0 ? cost / distance : null;
  }

  /// Usual distance per day over the last 90 days of readings.
  static double? dailyDistance(Iterable<OdometerReading> readings) {
    final ordered = [...readings]..sort((a, b) => a.date.compareTo(b.date));
    if (ordered.length < 2) return null;
    final last = ordered.last;
    final from = last.date.subtract(const Duration(days: 90));
    final first = ordered.firstWhere((item) => !item.date.isBefore(from));
    final days = last.date.difference(first.date).inHours / 24;
    final distance = last.odometer - first.odometer;
    return days >= 3 && distance > 0 ? distance / days : null;
  }

  /// Null until there is a tank size, three full tanks and a riding pace.
  static RangeEstimate? range({
    required Iterable<FuelLogEntry> entries,
    required Iterable<OdometerReading> readings,
    required double? tankCapacity,
    required DateTime now,
  }) {
    if (tankCapacity == null || tankCapacity <= 0) return null;
    final ordered = sorted(entries);
    final fullTanks = ordered.where((entry) => entry.isFullTank).toList();
    final average = averageMileage(segments(ordered));
    final daily = dailyDistance(readings);
    if (fullTanks.length < 3 || average == null || daily == null) return null;

    final lastFull = fullTanks.last;
    final after = ordered.skip(ordered.indexOf(lastFull) + 1).toList();
    // A forgotten refuel since the full tank makes the level unknown.
    if (after.any((entry) => entry.missedPrevious)) return null;
    final latest = readings.reduce((a, b) => b.odometer > a.odometer ? b : a);
    final daysSince = now.difference(latest.date).inHours / 24;
    final ridden =
        latest.odometer -
        lastFull.odometer +
        (daysSince > 0 ? daysSince * daily : 0);
    final added = after.fold(0.0, (sum, entry) => sum + entry.fuelQuantity);
    final left = (tankCapacity + added - ridden / average).clamp(
      0.0,
      tankCapacity,
    );
    return RangeEstimate(
      distanceLeft: left * average,
      fraction: left / tankCapacity,
      dailyDistance: daily,
    );
  }

  /// True when the last two full tanks both used clearly more fuel than the
  /// tanks before them.
  static bool mileageDropped(List<TankSegment> segments) {
    if (segments.length < 5) return false;
    final usual = averageMileage(segments.take(segments.length - 2));
    if (usual == null) return false;
    return segments
        .skip(segments.length - 2)
        .every((segment) => segment.mileage < usual * 0.9);
  }

  /// Why a new reading looks wrong next to its neighbours, or null if it fits.
  static OdometerProblem? checkOdometer({
    required double odometer,
    required DateTime date,
    required Iterable<OdometerReading> others,
  }) {
    final before = others.where((item) => item.date.isBefore(date));
    final after = others.where((item) => item.date.isAfter(date));
    if (before.isNotEmpty) {
      final highest = before.reduce((a, b) => b.odometer > a.odometer ? b : a);
      if (odometer < highest.odometer) {
        return OdometerProblem(tooLow: true, other: highest);
      }
      final days = date.difference(highest.date).inHours / 24;
      if (odometer - highest.odometer > 1500 * (days < 1 ? 1 : days)) {
        return OdometerProblem(tooLow: false, other: highest);
      }
    }
    if (after.isNotEmpty) {
      final lowest = after.reduce((a, b) => b.odometer < a.odometer ? b : a);
      if (odometer > lowest.odometer) {
        return OdometerProblem(tooLow: false, other: lowest);
      }
    }
    return null;
  }
}

class OdometerProblem {
  const OdometerProblem({required this.tooLow, required this.other});

  final bool tooLow;
  final OdometerReading other;
}
