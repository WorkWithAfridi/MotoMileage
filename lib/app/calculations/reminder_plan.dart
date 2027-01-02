import '../localization/app_translations.dart';
import '../models/app_settings.dart';
import '../models/bike_document.dart';
import 'service_plan.dart';

class PlannedReminder {
  const PlannedReminder({
    required this.key,
    required this.when,
    required this.title,
    required this.body,
  });

  final String key;
  final DateTime when;
  final String title;
  final String body;

  /// Stable across launches, so rescheduling replaces instead of duplicating.
  int get id {
    var hash = 0x811c9dc5;
    for (final unit in key.codeUnits) {
      hash = ((hash ^ unit) * 0x01000193) & 0x7fffffff;
    }
    return hash;
  }
}

/// Everything about one bike that reminders depend on.
class BikeReminderInput {
  const BikeReminderInput({
    required this.bikeId,
    required this.bikeName,
    required this.isActive,
    required this.services,
    required this.documents,
    required this.dailyDistance,
    required this.lastReading,
  });

  final String bikeId;
  final String bikeName;
  final bool isActive;
  final List<ServiceStatus> services;
  final List<BikeDocument> documents;
  final double? dailyDistance;
  final DateTime? lastReading;
}

/// Decides which notifications to schedule. Notification text stays readable
/// on a lock screen: no costs and no document numbers.
abstract final class ReminderPlan {
  static List<PlannedReminder> build({
    required AppSettings settings,
    required Iterable<BikeReminderInput> bikes,
    required DateTime now,
  }) {
    final result = <PlannedReminder>[];
    for (final bike in bikes) {
      if (settings.serviceReminders) {
        for (final service in bike.services) {
          final when = _serviceDay(service, bike.dailyDistance, now);
          if (when == null) continue;
          result.add(
            PlannedReminder(
              key: 'service/${bike.bikeId}/${service.key}',
              when: when,
              title: service.title.tx,
              body: 'Due soon on @bike. Open the app to check.'.txParams({
                'bike': bike.bikeName,
              }),
            ),
          );
        }
      }
      if (settings.documentReminders) {
        for (final document in bike.documents) {
          for (final lead in {document.reminderDays, 1}) {
            final when = DateTime(
              document.expiry.year,
              document.expiry.month,
              document.expiry.day - lead,
              9,
            );
            if (!when.isAfter(now)) continue;
            result.add(
              PlannedReminder(
                key: 'document/${document.id}/$lead',
                when: when,
                title: document.title.tx,
                body:
                    (lead == 1
                            ? 'Expires tomorrow for @bike.'
                            : 'Expires in @days days for @bike.')
                        .txParams({'days': lead, 'bike': bike.bikeName}),
              ),
            );
          }
        }
      }
      final reading = bike.lastReading;
      if (settings.odometerCheckIn && bike.isActive && reading != null) {
        var when = DateTime(reading.year, reading.month, reading.day + 14, 18);
        if (!when.isAfter(now)) {
          when = DateTime(now.year, now.month, now.day + 7, 18);
        }
        result.add(
          PlannedReminder(
            key: 'odometer/${bike.bikeId}',
            when: when,
            title: 'What does the odometer say?'.tx,
            body: 'A quick reading keeps @bike up to date.'.txParams({
              'bike': bike.bikeName,
            }),
          ),
        );
      }
    }
    return result..sort((a, b) => a.when.compareTo(b.when));
  }

  /// Three days before the job is due, by date or by the usual riding pace.
  /// Jobs already overdue are on the Today screen and do not nag.
  static DateTime? _serviceDay(
    ServiceStatus service,
    double? dailyDistance,
    DateTime now,
  ) {
    if (service.state == ServiceState.overdue) return null;
    if (service.schedule?.reminder == false) return null;
    DateTime? due = service.dueDate;
    final distance = service.remainingDistance;
    if (distance != null && dailyDistance != null && dailyDistance > 0) {
      final days = distance / dailyDistance;
      if (days < 3650) {
        final projected = now.add(Duration(days: days.ceil()));
        if (due == null || projected.isBefore(due)) due = projected;
      }
    }
    if (due == null) return null;
    for (final lead in const [3, 0]) {
      final when = DateTime(due.year, due.month, due.day - lead, 9);
      if (when.isAfter(now)) return when;
    }
    return null;
  }
}
