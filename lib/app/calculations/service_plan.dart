import '../constants.dart';
import '../models/maintenance_entry.dart';
import '../models/service_schedule.dart';

enum ServiceState { overdue, soon, ok, unscheduled }

/// One recurring job: its schedule, its history and how close it is to due.
///
/// Every screen, notification and widget reads due state from here, so they
/// can never disagree.
class ServiceStatus {
  const ServiceStatus({
    required this.key,
    required this.type,
    required this.customType,
    required this.schedule,
    required this.history,
    required this.dueOdometer,
    required this.dueDate,
    required this.remainingDistance,
    required this.remainingDays,
    required this.progress,
    required this.state,
  });

  final String key;
  final MaintenanceType type;
  final String? customType;
  final ServiceSchedule? schedule;

  /// Newest first. Empty for a job that was planned but never logged.
  final List<MaintenanceEntry> history;
  final double? dueOdometer;
  final DateTime? dueDate;
  final double? remainingDistance;
  final int? remainingDays;

  /// Share of the interval used. 1 or more means overdue.
  final double? progress;
  final ServiceState state;

  MaintenanceEntry? get latest => history.isEmpty ? null : history.first;

  bool get needsAttention =>
      state == ServiceState.overdue || state == ServiceState.soon;

  String get title {
    final custom = customType?.trim() ?? '';
    return type == MaintenanceType.custom && custom.isNotEmpty
        ? custom
        : type.label;
  }

  /// Which limit is being hit first, when both are set.
  bool get dueByDate {
    if (remainingDays == null) return false;
    if (remainingDistance == null) return true;
    if (remainingDistance! <= 0) return false;
    return remainingDays! <= 0 || _byTimeFirst;
  }

  bool get _byTimeFirst {
    final interval = schedule?.intervalDistance;
    final months = schedule?.intervalMonths;
    if (interval == null || months == null) return false;
    return remainingDays! / (months * 30.4) < remainingDistance! / interval;
  }
}

abstract final class ServicePlan {
  /// A job counts as "soon" once 90% of its interval is used.
  static const soonAt = 0.9;

  static List<ServiceStatus> build({
    required Iterable<MaintenanceEntry> entries,
    required Iterable<ServiceSchedule> schedules,
    required double? odometer,
    required DateTime now,
  }) {
    final history = <String, List<MaintenanceEntry>>{};
    for (final entry in entries) {
      history.putIfAbsent(entry.serviceKey, () => []).add(entry);
    }
    for (final list in history.values) {
      list.sort((a, b) => compareServiceEntries(b, a));
    }
    final plans = {for (final plan in schedules) plan.serviceKey: plan};
    final statuses = [
      for (final key in {...plans.keys, ...history.keys})
        _status(key, plans[key], history[key] ?? const [], odometer, now),
    ];
    return statuses..sort(_byUrgency);
  }

  static ServiceStatus _status(
    String key,
    ServiceSchedule? plan,
    List<MaintenanceEntry> history,
    double? odometer,
    DateTime now,
  ) {
    final latest = history.isEmpty ? null : history.first;
    final fromOdometer = latest?.odometer ?? plan?.startOdometer;
    final fromDate = latest?.date ?? plan?.startDate;

    double? dueOdometer;
    final interval = plan?.intervalDistance;
    if (interval != null && interval > 0) {
      if (fromOdometer != null) dueOdometer = fromOdometer + interval;
    } else if (plan == null) {
      dueOdometer = latest?.nextDueOdometer;
    }
    final months = plan?.intervalMonths;
    final dueDate = months != null && months > 0 && fromDate != null
        ? addMonths(fromDate, months)
        : null;

    final remainingDistance = dueOdometer == null || odometer == null
        ? null
        : dueOdometer - odometer;
    final remainingDays = dueDate == null ? null : _days(now, dueDate);

    double? progress;
    void consider(double value) {
      if (!value.isFinite) return;
      if (progress == null || value > progress!) progress = value;
    }

    if (remainingDistance != null && fromOdometer != null) {
      final span = dueOdometer! - fromOdometer;
      if (span > 0) {
        consider((odometer! - fromOdometer) / span);
      } else if (remainingDistance <= 0) {
        consider(1);
      }
    }
    if (remainingDays != null) {
      final span = _days(fromDate!, dueDate!);
      if (span > 0) consider((span - remainingDays) / span);
    }

    final overdue =
        (remainingDistance != null && remainingDistance <= 0) ||
        (remainingDays != null && remainingDays <= 0);
    final state = overdue
        ? ServiceState.overdue
        : dueOdometer == null && dueDate == null
        ? ServiceState.unscheduled
        : (progress ?? 0) >= soonAt
        ? ServiceState.soon
        : ServiceState.ok;

    return ServiceStatus(
      key: key,
      type: latest?.type ?? plan!.type,
      customType: latest?.customType ?? plan?.customType,
      schedule: plan,
      history: history,
      dueOdometer: dueOdometer,
      dueDate: dueDate,
      remainingDistance: remainingDistance,
      remainingDays: remainingDays,
      progress: progress == null ? null : (progress! < 0 ? 0 : progress),
      state: state,
    );
  }

  static int _byUrgency(ServiceStatus a, ServiceStatus b) {
    final byState = a.state.index.compareTo(b.state.index);
    if (byState != 0) return byState;
    final byProgress = (b.progress ?? -1).compareTo(a.progress ?? -1);
    return byProgress != 0 ? byProgress : a.title.compareTo(b.title);
  }

  static int _days(DateTime from, DateTime to) => DateTime.utc(
    to.year,
    to.month,
    to.day,
  ).difference(DateTime.utc(from.year, from.month, from.day)).inDays;

  /// 31 January plus one month is the last day of February, not 3 March.
  static DateTime addMonths(DateTime date, int months) {
    final lastDay = DateTime(date.year, date.month + months + 1, 0).day;
    return DateTime(
      date.year,
      date.month + months,
      date.day > lastDay ? lastDay : date.day,
    );
  }

  /// Starting points for common jobs, in kilometres and months. Riders are
  /// told to check their own manual.
  static ({double? kilometres, int? months}) preset(MaintenanceType type) =>
      switch (type) {
        MaintenanceType.oilChange => (kilometres: 3000, months: 6),
        MaintenanceType.chainLube => (kilometres: 500, months: 1),
        MaintenanceType.brakeService => (kilometres: 5000, months: 12),
        MaintenanceType.airFilter => (kilometres: 6000, months: 12),
        MaintenanceType.sparkPlug => (kilometres: 10000, months: null),
        MaintenanceType.coolantFlush => (kilometres: 20000, months: 24),
        MaintenanceType.tireChange => (kilometres: 15000, months: 60),
        MaintenanceType.batteryService => (kilometres: null, months: 6),
        MaintenanceType.custom => (kilometres: null, months: null),
      };
}
