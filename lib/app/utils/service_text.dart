import '../calculations/service_plan.dart';
import '../localization/app_translations.dart';
import 'formatters.dart';
import 'units.dart';

/// The one sentence used for a job's due state on screens, in widgets and for
/// screen readers.
abstract final class ServiceText {
  static String due(ServiceStatus status, Units units) {
    if (status.state == ServiceState.unscheduled) return 'No schedule'.tx;
    if (status.dueByDate) {
      final days = status.remainingDays!;
      if (days == -1) return '1 day overdue'.tx;
      if (days < 0) {
        return '@days days overdue'.txParams({'days': -days});
      }
      if (days == 0) return 'Due today'.tx;
      if (days == 1) return 'Due tomorrow'.tx;
      return 'In @days days'.txParams({'days': days});
    }
    final distance = status.remainingDistance;
    // Planned by distance, but no odometer reading exists yet.
    if (distance == null) return 'Waiting for an odometer reading'.tx;
    if (distance <= 0) {
      return '@distance overdue'.txParams({
        'distance': units.distance(-distance),
      });
    }
    return '@distance left'.txParams({'distance': units.distance(distance)});
  }

  static String interval(ServiceStatus status, Units units) {
    final distance = status.schedule?.intervalDistance;
    final months = status.schedule?.intervalMonths;
    if (distance != null && months != null) {
      return (months == 1
              ? 'Every @distance or month'
              : 'Every @distance or @months months')
          .txParams({'distance': units.distance(distance), 'months': months});
    }
    if (distance != null) {
      return 'Every @distance'.txParams({'distance': units.distance(distance)});
    }
    if (months == 1) return 'Every month'.tx;
    if (months != null) {
      return 'Every @months months'.txParams({'months': months});
    }
    return 'No schedule'.tx;
  }

  static String? last(ServiceStatus status, Units units) {
    final latest = status.latest;
    if (latest == null) return null;
    return 'Last done @date at @distance'.txParams({
      'date': AppFormatters.date(latest.date),
      'distance': units.distance(latest.odometer),
    });
  }
}
