import 'package:flutter_test/flutter_test.dart';
import 'package:motomileage/app/calculations/fuel_math.dart';
import 'package:motomileage/app/calculations/milestones.dart';
import 'package:motomileage/app/calculations/reminder_plan.dart';
import 'package:motomileage/app/calculations/service_plan.dart';
import 'package:motomileage/app/constants.dart';
import 'package:motomileage/app/models/app_settings.dart';
import 'package:motomileage/app/models/bike_document.dart';
import 'package:motomileage/app/models/fuel_log_entry.dart';
import 'package:motomileage/app/models/maintenance_entry.dart';
import 'package:motomileage/app/models/service_schedule.dart';

var _ids = 0;

FuelLogEntry fuel(
  int day,
  double odometer,
  double quantity, {
  bool full = true,
  bool missed = false,
}) => FuelLogEntry(
  id: 'fuel-${_ids++}',
  bikeId: 'bike',
  odometer: odometer,
  fuelQuantity: quantity,
  totalCost: quantity * 100,
  date: DateTime(2026, 1, day),
  isFullTank: full,
  missedPrevious: missed,
);

MaintenanceEntry service(
  DateTime date,
  double odometer, {
  double? next,
  MaintenanceType type = MaintenanceType.oilChange,
  String? custom,
}) => MaintenanceEntry(
  id: 'service-${_ids++}',
  bikeId: 'bike',
  type: type,
  customType: custom,
  odometer: odometer,
  nextDueOdometer: next,
  date: date,
);

ServiceSchedule schedule({
  double? distance,
  int? months,
  bool reminder = true,
}) => ServiceSchedule(
  id: 'schedule',
  bikeId: 'bike',
  type: MaintenanceType.oilChange,
  intervalDistance: distance,
  intervalMonths: months,
  reminder: reminder,
  startOdometer: 1000,
  startDate: DateTime(2026, 1, 1),
);

void main() {
  group('mileage', () {
    test('a partial refuel is counted in the next full tank', () {
      final entries = [
        fuel(1, 1000, 10),
        fuel(5, 1200, 3, full: false),
        fuel(9, 1500, 7),
      ];
      final tank = FuelMath.segments(entries).single;
      expect(tank.distance, 500);
      expect(tank.fuel, 10);
      expect(tank.mileage, 50);

      final derived = FuelMath.withDerived(entries);
      expect(derived[1].mileage, isNull);
      expect(derived[1].tripDistance, 200);
      expect(derived[2].mileage, 50);
      expect(derived[2].costPerDistance, 2);
    });

    test('a missed refuel breaks the chain once, then it recovers', () {
      final tanks = FuelMath.segments([
        fuel(1, 1000, 10),
        fuel(5, 1400, 5, missed: true),
        fuel(9, 1700, 6),
      ]);
      expect(tanks.single.distance, 300);
      expect(tanks.single.mileage, 50);
    });

    test('the average weighs distance, not the number of tanks', () {
      final tanks = FuelMath.segments([
        fuel(1, 1000, 10),
        fuel(2, 1010, 1), // 10 per litre over 10
        fuel(9, 1510, 10), // 50 per litre over 500
      ]);
      expect(FuelMath.averageMileage(tanks), closeTo(510 / 11, 1e-9));
    });

    test('a falling odometer or an empty list gives no figure', () {
      expect(FuelMath.segments([fuel(1, 2000, 5), fuel(2, 1900, 5)]), isEmpty);
      expect(FuelMath.averageMileage(const []), isNull);
      expect(FuelMath.costPerDistance(const []), isNull);
    });

    test('a drop needs two bad tanks in a row against a real history', () {
      List<TankSegment> history(List<double> litres) => FuelMath.segments([
        fuel(1, 1000, 5),
        for (var i = 0; i < litres.length; i++)
          fuel(i + 2, 1000 + (i + 1) * 200, litres[i]),
      ]);
      expect(FuelMath.mileageDropped(history([4, 4, 4, 5, 5])), isTrue);
      expect(FuelMath.mileageDropped(history([4, 4, 4, 4, 5])), isFalse);
      expect(FuelMath.mileageDropped(history([4, 4, 5, 5])), isFalse);
    });
  });

  group('range', () {
    final entries = [fuel(1, 1000, 5), fuel(11, 1200, 4), fuel(21, 1400, 4)];
    final readings = [
      for (final item in entries) (date: item.date, odometer: item.odometer),
    ];

    test('counts down from the last full tank at the usual pace', () {
      final range = FuelMath.range(
        entries: entries,
        readings: readings,
        tankCapacity: 10,
        now: DateTime(2026, 1, 26),
      )!;
      // 50 km per litre, 20 km a day, five days since the last full tank.
      expect(range.dailyDistance, 20);
      expect(range.distanceLeft, closeTo(400, 1e-6));
      expect(range.fraction, closeTo(0.8, 1e-9));
    });

    test('never goes below empty', () {
      final range = FuelMath.range(
        entries: entries,
        readings: readings,
        tankCapacity: 10,
        now: DateTime(2026, 12, 1),
      )!;
      expect(range.distanceLeft, 0);
    });

    test('needs a tank size and three full tanks', () {
      RangeEstimate? of(List<FuelLogEntry> list, double? tank) =>
          FuelMath.range(
            entries: list,
            readings: readings,
            tankCapacity: tank,
            now: DateTime(2026, 1, 26),
          );
      expect(of(entries, null), isNull);
      expect(of(entries.take(2).toList(), 10), isNull);
    });
  });

  test('odometer check flags readings that contradict their neighbours', () {
    final others = [
      (date: DateTime(2026, 1, 1), odometer: 1000.0),
      (date: DateTime(2026, 1, 20), odometer: 1400.0),
    ];
    OdometerProblem? check(double odometer, int day) => FuelMath.checkOdometer(
      odometer: odometer,
      date: DateTime(2026, 1, day),
      others: others,
    );
    expect(check(1200, 10), isNull);
    expect(check(900, 10)!.tooLow, isTrue);
    expect(check(1500, 10)!.tooLow, isFalse);
    expect(check(1300, 25)!.tooLow, isTrue);
    expect(check(14500, 21)!.tooLow, isFalse);
  });

  group('service plan', () {
    ServiceStatus one({
      List<MaintenanceEntry> entries = const [],
      List<ServiceSchedule> schedules = const [],
      double? odometer,
      DateTime? now,
    }) => ServicePlan.build(
      entries: entries,
      schedules: schedules,
      odometer: odometer,
      now: now ?? DateTime(2026, 1, 2),
    ).single;

    test('moves from ok to soon to overdue by distance', () {
      final plan = [schedule(distance: 1000)];
      expect(one(schedules: plan, odometer: 1500).state, ServiceState.ok);
      expect(one(schedules: plan, odometer: 1900).state, ServiceState.soon);
      final due = one(schedules: plan, odometer: 2100);
      expect(due.state, ServiceState.overdue);
      expect(due.remainingDistance, -100);
    });

    test('whichever limit comes first decides', () {
      final plan = [schedule(distance: 3000, months: 6)];
      final byDate = one(
        schedules: plan,
        odometer: 1100,
        now: DateTime(2026, 7, 2),
      );
      expect(byDate.state, ServiceState.overdue);
      expect(byDate.dueByDate, isTrue);
      final byDistance = one(schedules: plan, odometer: 4100);
      expect(byDistance.state, ServiceState.overdue);
      expect(byDistance.dueByDate, isFalse);
    });

    test('logging the job again restarts the count', () {
      final status = one(
        schedules: [schedule(distance: 1000)],
        entries: [
          service(DateTime(2026, 1, 1), 1000),
          service(DateTime(2026, 2, 1), 2100),
        ],
        odometer: 2200,
        now: DateTime(2026, 2, 2),
      );
      expect(status.state, ServiceState.ok);
      expect(status.dueOdometer, 3100);
      expect(status.history, hasLength(2));
    });

    test('a removed schedule stops counting, history stays', () {
      final status = one(
        entries: [service(DateTime(2026, 1, 1), 1000)],
        odometer: 9000,
      );
      expect(status.state, ServiceState.unscheduled);
      expect(status.needsAttention, isFalse);
    });

    test('custom jobs with the same name are one job', () {
      final statuses = ServicePlan.build(
        entries: [
          service(
            DateTime(2026, 1, 1),
            1,
            type: MaintenanceType.custom,
            custom: 'Fork oil',
          ),
          service(
            DateTime(2026, 2, 1),
            2,
            type: MaintenanceType.custom,
            custom: ' fork oil ',
          ),
        ],
        schedules: const [],
        odometer: 2,
        now: DateTime(2026, 2, 2),
      );
      expect(statuses, hasLength(1));
    });

    test('old entries keep the interval the rider chose', () {
      final plan = ServiceSchedule.fromHistory('bike', [
        service(DateTime(2026, 1, 1), 1000, next: 2000),
        service(DateTime(2026, 2, 1), 2000, next: 3500),
        service(DateTime(2026, 2, 1), 2000, type: MaintenanceType.chainLube),
      ]);
      expect(plan.single.intervalDistance, 1500);
      expect(plan.single.type, MaintenanceType.oilChange);
    });

    test('month ends stay inside the target month', () {
      expect(
        ServicePlan.addMonths(DateTime(2026, 1, 31), 1),
        DateTime(2026, 2, 28),
      );
      expect(
        ServicePlan.addMonths(DateTime(2026, 11, 30), 3),
        DateTime(2027, 2, 28),
      );
    });
  });

  group('reminders', () {
    final now = DateTime(2026, 3, 1, 12);
    final on = AppSettings.defaults.copyWith(
      serviceReminders: true,
      documentReminders: true,
      odometerCheckIn: true,
    );
    final paper = BikeDocument(
      id: 'paper',
      bikeId: 'bike',
      type: DocumentType.insurance,
      expiry: DateTime(2026, 4, 1),
      reminderDays: 14,
    );

    List<PlannedReminder> plan({
      AppSettings? settings,
      bool active = true,
      double odometer = 1500,
      bool reminder = true,
      DateTime? reading,
    }) => ReminderPlan.build(
      settings: settings ?? on,
      now: now,
      bikes: [
        BikeReminderInput(
          bikeId: 'bike',
          bikeName: 'Roadster',
          isActive: active,
          services: ServicePlan.build(
            entries: const [],
            schedules: [schedule(distance: 1000, reminder: reminder)],
            odometer: odometer,
            now: now,
          ),
          documents: [paper],
          dailyDistance: 20,
          lastReading: reading ?? DateTime(2026, 2, 27),
        ),
      ],
    );

    DateTime? whenOf(List<PlannedReminder> plan, String prefix) =>
        plan.where((item) => item.key.startsWith(prefix)).firstOrNull?.when;

    test('nothing is planned until the rider turns a switch on', () {
      expect(AppSettings.defaults.anyReminder, isFalse);
      expect(plan(settings: AppSettings.defaults), isEmpty);
    });

    test('services fire three days before the projected day', () {
      // 500 left at 20 a day is 25 days: 26 March, minus three.
      expect(whenOf(plan(), 'service/'), DateTime(2026, 3, 23, 9));
      expect(whenOf(plan(odometer: 2500), 'service/'), isNull);
      expect(whenOf(plan(reminder: false), 'service/'), isNull);
    });

    test('papers fire at the chosen lead and the day before', () {
      expect(
        plan()
            .where((item) => item.key.startsWith('document/'))
            .map((item) => item.when),
        [DateTime(2026, 3, 18, 9), DateTime(2026, 3, 31, 9)],
      );
    });

    test('the odometer question is for the active bike, never in the past', () {
      expect(whenOf(plan(), 'odometer/'), DateTime(2026, 3, 13, 18));
      expect(whenOf(plan(active: false), 'odometer/'), isNull);
      expect(
        whenOf(plan(reading: DateTime(2025, 6, 1)), 'odometer/')!.isAfter(now),
        isTrue,
      );
    });

    test('ids are stable and distinct, text holds no money', () {
      final items = plan();
      expect(items.map((item) => item.id).toSet(), hasLength(items.length));
      expect(plan().map((item) => item.id), items.map((item) => item.id));
      for (final item in items) {
        expect('${item.title}${item.body}', isNot(contains(r'$')));
      }
    });
  });

  test('milestones ignore distance from before the first record', () {
    final reached = Milestones.reached(
      readings: [
        (date: DateTime(2024, 1, 10), odometer: 4000.0),
        (date: DateTime(2025, 6, 1), odometer: 10200.0),
      ],
      fuel: [for (var i = 0; i < 10; i++) fuel(i + 1, 5000.0 + i, 1)],
      now: DateTime(2026, 2, 1),
    );
    expect(reached.map((item) => item.id).toSet(), {
      'odometer_5000',
      'odometer_10000',
      'years_1',
      'years_2',
      'refuels_10',
    });
    expect(Milestones.nextOdometer(10200)!.value, 25000);
    expect(Milestones.nextOdometer(null), isNull);
  });
}
