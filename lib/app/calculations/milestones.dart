import '../models/fuel_log_entry.dart';
import 'fuel_math.dart';

enum MilestoneKind { odometer, refuels, years }

class Milestone {
  const Milestone({required this.kind, required this.value, this.reachedOn});

  final MilestoneKind kind;
  final int value;

  /// Null while it is still ahead.
  final DateTime? reachedOn;

  String get id => '${kind.name}_$value';
}

/// Facts about the bike, not goals to chase: no streaks and nothing to lose.
abstract final class Milestones {
  static const _odometer = [
    1000, 5000, 10000, 25000, 50000, 75000, 100000, 150000, 200000, 250000, //
  ];
  static const _refuels = [10, 50, 100, 250, 500, 1000];

  /// Reached milestones, newest first. Distance already on the clock before
  /// the first reading does not count.
  static List<Milestone> reached({
    required Iterable<OdometerReading> readings,
    required Iterable<FuelLogEntry> fuel,
    required DateTime now,
  }) {
    final ordered = [...readings]..sort((a, b) => a.date.compareTo(b.date));
    final refuels = FuelMath.sorted(fuel);
    final result = <Milestone>[];
    if (ordered.isNotEmpty) {
      final start = ordered.first.odometer;
      for (final value in _odometer) {
        if (start >= value) continue;
        for (final reading in ordered) {
          if (reading.odometer < value) continue;
          result.add(
            Milestone(
              kind: MilestoneKind.odometer,
              value: value,
              reachedOn: reading.date,
            ),
          );
          break;
        }
      }
      final first = ordered.first.date;
      for (var years = 1; years <= 50; years++) {
        final day = DateTime(first.year + years, first.month, first.day);
        if (day.isAfter(now)) break;
        result.add(
          Milestone(kind: MilestoneKind.years, value: years, reachedOn: day),
        );
      }
    }
    for (final value in _refuels) {
      if (refuels.length < value) break;
      result.add(
        Milestone(
          kind: MilestoneKind.refuels,
          value: value,
          reachedOn: refuels[value - 1].date,
        ),
      );
    }
    return result..sort((a, b) => b.reachedOn!.compareTo(a.reachedOn!));
  }

  static Milestone? nextOdometer(double? odometer) {
    if (odometer == null) return null;
    for (final value in _odometer) {
      if (value > odometer) {
        return Milestone(kind: MilestoneKind.odometer, value: value);
      }
    }
    return null;
  }
}
