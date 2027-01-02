import 'dart:convert';

import '../calculations/fuel_math.dart';
import '../constants.dart';
import '../models/app_settings.dart';
import '../models/bike.dart';
import '../models/bike_document.dart';
import '../models/bike_note.dart';
import '../models/expense.dart';
import '../models/fuel_log_entry.dart';
import '../models/maintenance_entry.dart';
import '../services/local_storage_service.dart';

class DemoDataService {
  DemoDataService(this._storage);

  final LocalStorageService _storage;

  Future<void> populateDemoData() async {
    final now = DateTime.now();

    final bikes = [
      Bike(
        id: 'bike_demo_1',
        name: 'Dhaka Commute',
        manufacturer: 'Yamaha',
        model: 'R15M',
        year: 2023,
        distanceUnit: DistanceUnit.km,
        fuelUnit: FuelUnit.liters,
        createdAt: now.subtract(const Duration(days: 410)),
        tankCapacity: 11,
      ),
      Bike(
        id: 'bike_demo_2',
        name: 'Weekend Tourer',
        manufacturer: 'Yamaha',
        model: 'FZS FI V3',
        year: 2021,
        distanceUnit: DistanceUnit.km,
        fuelUnit: FuelUnit.liters,
        createdAt: now.subtract(const Duration(days: 360)),
        tankCapacity: 13,
      ),
      Bike(
        id: 'bike_demo_3',
        name: 'Office Run',
        manufacturer: 'TVS',
        model: 'Apache RTR 160 4V',
        year: 2020,
        distanceUnit: DistanceUnit.km,
        fuelUnit: FuelUnit.liters,
        createdAt: now.subtract(const Duration(days: 320)),
        tankCapacity: 12,
      ),
      Bike(
        id: 'bike_demo_4',
        name: 'District Rider',
        manufacturer: 'Bajaj',
        model: 'Pulsar N160',
        year: 2023,
        distanceUnit: DistanceUnit.km,
        fuelUnit: FuelUnit.liters,
        createdAt: now.subtract(const Duration(days: 250)),
        tankCapacity: 14,
      ),
      Bike(
        id: 'bike_demo_5',
        name: 'CBR Legacy',
        manufacturer: 'Honda',
        model: 'CBR 150R',
        year: 2022,
        distanceUnit: DistanceUnit.km,
        fuelUnit: FuelUnit.liters,
        createdAt: now.subtract(const Duration(days: 300)),
        tankCapacity: 12,
      ),
    ];

    final settings = AppSettings.defaults.copyWith(
      currencySymbol: 'BDT',
      decimalPrecision: 2,
      defaultDistanceUnit: DistanceUnit.km,
      defaultFuelUnit: FuelUnit.liters,
      themePreset: AppThemePreset.volcanicAsh,
    );

    final bike1Fuel = _buildFuelSeries(
      bikeId: 'bike_demo_1',
      idPrefix: 'fuel_dhaka',
      count: 22,
      startOdometer: 18240,
      lastDate: now.subtract(const Duration(days: 2)),
      avgTripKm: 165,
      avgFuelLiters: 4.2,
      stationNames: const [
        'Padma Oil - Tejgaon',
        'Jamuna Filling - Farmgate',
        'Omera Pump - Banani',
        'Meghna Petroleum - Rampura',
        'Bashundhara Fuel - Badda',
      ],
      fuelTypes: const [
        FuelType.petrol,
        FuelType.octane,
        FuelType.petrol,
        FuelType.petrol,
        FuelType.octane,
      ],
      notesByIndex: {
        4: 'Heavy traffic week in Dhaka',
        11: 'Long ride to Narayanganj',
        19: 'Rainy day mileage drop',
      },
    );

    final bike2Fuel = _buildFuelSeries(
      bikeId: 'bike_demo_2',
      idPrefix: 'fuel_tour',
      count: 20,
      startOdometer: 9680,
      lastDate: now.subtract(const Duration(days: 4)),
      avgTripKm: 190,
      avgFuelLiters: 4.5,
      stationNames: const [
        'Padma Oil - Uttara',
        'Jamuna Pump - Tongi',
        'Omera Pump - Gazipur Chourasta',
        'Meghna Fuel - Mymensingh Road',
        'TK Pump - Abdullahpur',
      ],
      fuelTypes: const [
        FuelType.petrol,
        FuelType.octane,
        FuelType.petrol,
        FuelType.octane,
      ],
      notesByIndex: {
        2: 'Weekend ride to Bhawal',
        8: 'Tour with pillion and luggage',
        16: 'Highway focused ride',
      },
    );

    final bike3Fuel = _buildFuelSeries(
      bikeId: 'bike_demo_3',
      idPrefix: 'fuel_office',
      count: 18,
      startOdometer: 24150,
      lastDate: now.subtract(const Duration(days: 3)),
      avgTripKm: 135,
      avgFuelLiters: 3.7,
      stationNames: const [
        'Padma Oil - Mirpur 10',
        'Meghna Pump - Kazipara',
        'Jamuna Fuel - Agargaon',
        'Nitol Niloy Pump - Pallabi',
        'Omera Fuel - Kallyanpur',
      ],
      fuelTypes: const [
        FuelType.petrol,
        FuelType.petrol,
        FuelType.octane,
        FuelType.petrol,
      ],
      notesByIndex: {6: 'Office commute only', 14: 'Id holiday reduced usage'},
    );

    final bike4Fuel = _buildFuelSeries(
      bikeId: 'bike_demo_4',
      idPrefix: 'fuel_district',
      count: 17,
      startOdometer: 6280,
      lastDate: now.subtract(const Duration(days: 6)),
      avgTripKm: 220,
      avgFuelLiters: 5.0,
      stationNames: const [
        'Padma Oil - Comilla Bypass',
        'Jamuna Pump - Daudkandi',
        'Meghna Fuel - Chattogram Gate',
        'Omera Pump - Feni',
        'TK Filling - Chandina',
      ],
      fuelTypes: const [
        FuelType.petrol,
        FuelType.octane,
        FuelType.petrol,
        FuelType.octane,
        FuelType.petrol,
      ],
      notesByIndex: {
        1: 'Trip to Cumilla',
        9: 'Long run to Chattogram',
        15: 'Higher fuel use with highway speed',
      },
    );

    final bike5Fuel = _buildFuelSeries(
      bikeId: 'bike_demo_5',
      idPrefix: 'fuel_cbr',
      count: 16,
      startOdometer: 11320,
      lastDate: now.subtract(const Duration(days: 5)),
      avgTripKm: 175,
      avgFuelLiters: 4.3,
      stationNames: const [
        'Padma Oil - Dhanmondi',
        'Jamuna Pump - Science Lab',
        'Meghna Fuel - Shahbagh',
        'Omera Pump - Moghbazar',
        'TK Filling - Jatrabari',
      ],
      fuelTypes: const [
        FuelType.octane,
        FuelType.petrol,
        FuelType.octane,
        FuelType.petrol,
      ],
      notesByIndex: {
        3: 'Evening city run',
        10: 'Ride to Savar',
        14: 'Traffic-heavy day',
      },
    );

    final bike1Maintenance = [
      MaintenanceEntry(
        id: 'mnt_dhaka_1',
        bikeId: 'bike_demo_1',
        type: MaintenanceType.oilChange,
        odometer: 19880,
        date: _dateAt(bike1Fuel, 19880),
        notes: '10W-30 synthetic oil change',
        nextDueOdometer: 21380,
        cost: 1450,
        workshop: 'Yamaha Service Point, Tejgaon',
        parts: 'Yamalube 10W-40, 1 L',
      ),
      MaintenanceEntry(
        id: 'mnt_dhaka_2',
        bikeId: 'bike_demo_1',
        type: MaintenanceType.chainLube,
        odometer: 20920,
        date: _dateAt(bike1Fuel, 20920),
        notes: 'Chain cleaned and lubed at home',
        nextDueOdometer: 21420,
        cost: 180,
      ),
      MaintenanceEntry(
        id: 'mnt_dhaka_3',
        bikeId: 'bike_demo_1',
        type: MaintenanceType.brakeService,
        odometer: 21480,
        date: _dateAt(bike1Fuel, 21480),
        notes: 'Front brake pad replaced',
        nextDueOdometer: 24000,
        cost: 1900,
        workshop: 'Yamaha Service Point, Tejgaon',
        parts: 'Front brake pads',
      ),
      MaintenanceEntry(
        id: 'mnt_dhaka_4',
        bikeId: 'bike_demo_1',
        type: MaintenanceType.airFilter,
        odometer: 21610,
        date: _dateAt(bike1Fuel, 21610),
        notes: 'Air filter cleaned',
        nextDueOdometer: 22610,
        cost: 250,
      ),
    ];

    final bike2Maintenance = [
      MaintenanceEntry(
        id: 'mnt_tour_1',
        bikeId: 'bike_demo_2',
        type: MaintenanceType.oilChange,
        odometer: 10850,
        date: _dateAt(bike2Fuel, 10850),
        notes: 'Touring setup service',
        nextDueOdometer: 12350,
      ),
      MaintenanceEntry(
        id: 'mnt_tour_2',
        bikeId: 'bike_demo_2',
        type: MaintenanceType.sparkPlug,
        odometer: 11720,
        date: _dateAt(bike2Fuel, 11720),
        notes: 'Spark plug replaced',
        nextDueOdometer: 15720,
      ),
      MaintenanceEntry(
        id: 'mnt_tour_3',
        bikeId: 'bike_demo_2',
        type: MaintenanceType.tireChange,
        odometer: 12440,
        date: _dateAt(bike2Fuel, 12440),
        notes: 'Rear tire changed before long tour',
      ),
    ];

    final bike3Maintenance = [
      MaintenanceEntry(
        id: 'mnt_office_1',
        bikeId: 'bike_demo_3',
        type: MaintenanceType.chainLube,
        odometer: 24800,
        date: _dateAt(bike3Fuel, 24800),
        notes: 'Quick chain service',
        nextDueOdometer: 25300,
      ),
      MaintenanceEntry(
        id: 'mnt_office_2',
        bikeId: 'bike_demo_3',
        type: MaintenanceType.batteryService,
        odometer: 25260,
        date: _dateAt(bike3Fuel, 25260),
        notes: 'Battery water top-up and terminal clean',
      ),
      MaintenanceEntry(
        id: 'mnt_office_3',
        bikeId: 'bike_demo_3',
        type: MaintenanceType.custom,
        customType: 'Clutch Cable Adjustment',
        odometer: 25640,
        date: _dateAt(bike3Fuel, 25640),
        notes: 'Cable tightened for smoother feel',
      ),
    ];

    final bike4Maintenance = [
      MaintenanceEntry(
        id: 'mnt_district_1',
        bikeId: 'bike_demo_4',
        type: MaintenanceType.coolantFlush,
        odometer: 7080,
        date: _dateAt(bike4Fuel, 7080),
        notes: 'Coolant changed before summer rides',
        nextDueOdometer: 12080,
      ),
      MaintenanceEntry(
        id: 'mnt_district_2',
        bikeId: 'bike_demo_4',
        type: MaintenanceType.brakeService,
        odometer: 7930,
        date: _dateAt(bike4Fuel, 7930),
        notes: 'Rear brake shoe replaced',
        nextDueOdometer: 10930,
      ),
      MaintenanceEntry(
        id: 'mnt_district_3',
        bikeId: 'bike_demo_4',
        type: MaintenanceType.airFilter,
        odometer: 8450,
        date: _dateAt(bike4Fuel, 8450),
        notes: 'Air filter cleaning after dusty highway trip',
      ),
    ];

    final bike5Maintenance = [
      MaintenanceEntry(
        id: 'mnt_cbr_1',
        bikeId: 'bike_demo_5',
        type: MaintenanceType.oilChange,
        odometer: 12100,
        date: _dateAt(bike5Fuel, 12100),
        notes: 'Scheduled oil + filter service',
        nextDueOdometer: 13600,
      ),
      MaintenanceEntry(
        id: 'mnt_cbr_2',
        bikeId: 'bike_demo_5',
        type: MaintenanceType.chainLube,
        odometer: 12740,
        date: _dateAt(bike5Fuel, 12740),
        notes: 'Chain clean and lube',
        nextDueOdometer: 13240,
      ),
      MaintenanceEntry(
        id: 'mnt_cbr_3',
        bikeId: 'bike_demo_5',
        type: MaintenanceType.sparkPlug,
        odometer: 13020,
        date: _dateAt(bike5Fuel, 13020),
        notes: 'Spark plug replaced for smooth pickup',
      ),
    ];

    final fuel = {
      'bike_demo_1': bike1Fuel,
      'bike_demo_2': bike2Fuel,
      'bike_demo_3': bike3Fuel,
      'bike_demo_4': bike4Fuel,
      'bike_demo_5': bike5Fuel,
    };
    final maintenance = {
      'bike_demo_1': bike1Maintenance,
      'bike_demo_2': bike2Maintenance,
      'bike_demo_3': bike3Maintenance,
      'bike_demo_4': bike4Maintenance,
      'bike_demo_5': bike5Maintenance,
    };
    String encode(Iterable<Map<String, dynamic>> items) =>
        jsonEncode(items.toList());

    await _storage.replaceAll({
      StorageKeys.onboardingSeen: '1',
      StorageKeys.bikes: encode(bikes.map((bike) => bike.toMap())),
      StorageKeys.activeBikeId: 'bike_demo_1',
      StorageKeys.settings: jsonEncode(settings.toMap()),
      for (final MapEntry(key: id, value: entries) in fuel.entries)
        StorageKeys.fuelLogs(id): encode(entries.map((item) => item.toMap())),
      // Schedules are derived from these entries on first load.
      for (final MapEntry(key: id, value: entries) in maintenance.entries)
        StorageKeys.maintenance(id): encode(
          entries.map((item) => item.toMap()),
        ),
      StorageKeys.expenses('bike_demo_1'): encode([
        Expense(
          id: 'cost_dhaka_1',
          bikeId: 'bike_demo_1',
          category: ExpenseCategory.insurance,
          amount: 1850,
          date: now.subtract(const Duration(days: 150)),
          note: 'First-party, one year',
        ).toMap(),
        Expense(
          id: 'cost_dhaka_2',
          bikeId: 'bike_demo_1',
          category: ExpenseCategory.parking,
          amount: 60,
          date: now.subtract(const Duration(days: 17)),
        ).toMap(),
        Expense(
          id: 'cost_dhaka_3',
          bikeId: 'bike_demo_1',
          category: ExpenseCategory.gear,
          amount: 950,
          date: now.subtract(const Duration(days: 52)),
          note: 'Rain cover',
        ).toMap(),
      ]),
      StorageKeys.notes('bike_demo_1'): encode([
        BikeNote(
          id: 'note_dhaka_1',
          bikeId: 'bike_demo_1',
          date: now.subtract(const Duration(days: 6)),
          text: 'Front tyre pressure was low, filled to 29 psi',
        ).toMap(),
      ]),
      StorageKeys.documents('bike_demo_1'): encode([
        BikeDocument(
          id: 'paper_dhaka_1',
          bikeId: 'bike_demo_1',
          type: DocumentType.taxToken,
          expiry: now.add(const Duration(days: 9)),
        ).toMap(),
        BikeDocument(
          id: 'paper_dhaka_2',
          bikeId: 'bike_demo_1',
          type: DocumentType.insurance,
          expiry: now.add(const Duration(days: 215)),
        ).toMap(),
      ]),
    });
  }

  List<FuelLogEntry> _buildFuelSeries({
    required String bikeId,
    required String idPrefix,
    required int count,
    required double startOdometer,
    required DateTime lastDate,
    required double avgTripKm,
    required double avgFuelLiters,
    required List<String> stationNames,
    required List<FuelType> fuelTypes,
    required Map<int, String> notesByIndex,
  }) {
    final logs = <FuelLogEntry>[];
    var odometer = startOdometer;
    int gap(int index) => 9 + (index % 4);
    final total = [
      for (var i = 0; i < count; i++) gap(i),
    ].fold(0, (sum, days) => sum + days);
    var date = lastDate.subtract(Duration(days: total));

    for (var i = 0; i < count; i++) {
      final tripVariation = ((i % 5) - 2) * 9.0;
      final fuelVariation = ((i % 4) - 1.5) * 0.25;
      final trip = (avgTripKm + tripVariation).clamp(80, 340);
      final quantity = (avgFuelLiters + fuelVariation).clamp(2.2, 7.4);
      final type = fuelTypes[i % fuelTypes.length];
      final pricePerLiter = type == FuelType.octane ? 135.0 : 125.0;
      final cost = quantity * pricePerLiter;

      odometer += trip;
      date = date.add(Duration(days: gap(i)));

      logs.add(
        FuelLogEntry(
          id: '${idPrefix}_${i + 1}',
          bikeId: bikeId,
          odometer: _round2(odometer),
          fuelQuantity: _round2(quantity),
          totalCost: _round2(cost),
          date: date,
          fuelType: type,
          stationName: stationNames[i % stationNames.length],
          notes: notesByIndex[i],
        ),
      );
    }

    return FuelMath.withDerived(logs);
  }

  /// When the bike passed [odometer], going by its refuels.
  DateTime _dateAt(List<FuelLogEntry> fuel, double odometer) {
    for (var i = 1; i < fuel.length; i++) {
      final from = fuel[i - 1];
      final to = fuel[i];
      if (to.odometer < odometer) continue;
      final share = (odometer - from.odometer) / (to.odometer - from.odometer);
      final gap = to.date.difference(from.date).inMinutes;
      return from.date.add(Duration(minutes: (gap * share).round()));
    }
    return fuel.last.date;
  }

  double _round2(double value) {
    return (value * 100).roundToDouble() / 100;
  }
}
