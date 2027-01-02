import '../constants.dart';
import 'maintenance_entry.dart';

/// How often one job repeats. When both intervals are set, whichever comes
/// first makes the job due.
class ServiceSchedule {
  const ServiceSchedule({
    required this.id,
    required this.bikeId,
    required this.type,
    this.customType,
    this.intervalDistance,
    this.intervalMonths,
    this.reminder = true,
    this.startOdometer,
    required this.startDate,
  });

  final String id;
  final String bikeId;
  final MaintenanceType type;
  final String? customType;
  final double? intervalDistance;
  final int? intervalMonths;
  final bool reminder;

  /// Where counting starts while the job has never been logged.
  final double? startOdometer;
  final DateTime startDate;

  String get serviceKey => serviceKeyOf(type, customType);

  bool get repeats => (intervalDistance ?? 0) > 0 || (intervalMonths ?? 0) > 0;

  Map<String, dynamic> toMap() => {
    'id': id,
    'bikeId': bikeId,
    'type': type.name,
    'customType': customType,
    'intervalDistance': intervalDistance,
    'intervalMonths': intervalMonths,
    'reminder': reminder,
    'startOdometer': startOdometer,
    'startDate': startDate.toIso8601String(),
  };

  factory ServiceSchedule.fromMap(Map<String, dynamic> map) => ServiceSchedule(
    id: map['id'] as String,
    bikeId: map['bikeId'] as String,
    type: MaintenanceType.values.firstWhere(
      (value) => value.name == map['type'],
      orElse: () => MaintenanceType.custom,
    ),
    customType: map['customType'] as String?,
    intervalDistance: (map['intervalDistance'] as num?)?.toDouble(),
    intervalMonths: (map['intervalMonths'] as num?)?.toInt(),
    reminder: map['reminder'] as bool? ?? true,
    startOdometer: (map['startOdometer'] as num?)?.toDouble(),
    startDate:
        DateTime.tryParse(map['startDate'] as String? ?? '') ?? DateTime.now(),
  );

  /// Before 3.0 an entry only stored the next due odometer. The gap between
  /// the two readings of the newest entry is the interval the rider chose.
  static List<ServiceSchedule> fromHistory(
    String bikeId,
    Iterable<MaintenanceEntry> entries,
  ) {
    final newest = <String, MaintenanceEntry>{};
    for (final entry in entries) {
      final current = newest[entry.serviceKey];
      if (current == null || compareServiceEntries(entry, current) > 0) {
        newest[entry.serviceKey] = entry;
      }
    }
    return [
      for (final entry in newest.values)
        if ((entry.nextDueOdometer ?? 0) > entry.odometer)
          ServiceSchedule(
            id: 'schedule_${entry.id}',
            bikeId: bikeId,
            type: entry.type,
            customType: entry.customType,
            intervalDistance: entry.nextDueOdometer! - entry.odometer,
            startOdometer: entry.odometer,
            startDate: entry.date,
          ),
    ];
  }
}

/// Oldest first, by date and then by odometer.
int compareServiceEntries(MaintenanceEntry a, MaintenanceEntry b) {
  final byDate = a.date.compareTo(b.date);
  return byDate != 0 ? byDate : a.odometer.compareTo(b.odometer);
}
