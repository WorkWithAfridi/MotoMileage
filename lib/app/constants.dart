class StorageKeys {
  static const bikes = 'bikes';
  static const activeBikeId = 'active_bike_id';
  static const settings = 'settings';
  static const onboardingSeen = 'onboarding_seen';

  static String fuelLogs(String bikeId) => 'fuel_logs_$bikeId';
  static String maintenance(String bikeId) => 'maintenance_$bikeId';
  static String schedules(String bikeId) => 'schedules_$bikeId';
  static String expenses(String bikeId) => 'expenses_$bikeId';
  static String notes(String bikeId) => 'notes_$bikeId';
  static String documents(String bikeId) => 'documents_$bikeId';

  /// Every key that belongs to one bike. Deleting a bike removes all of them.
  static List<String> bikeScoped(String bikeId) => [
    fuelLogs(bikeId),
    maintenance(bikeId),
    schedules(bikeId),
    expenses(bikeId),
    notes(bikeId),
    documents(bikeId),
  ];
}

enum DistanceUnit { km, miles }

enum FuelUnit { liters, gallons }

enum FuelType { petrol, diesel, octane, electric, custom }

enum MaintenanceType {
  oilChange,
  chainLube,
  brakeService,
  airFilter,
  sparkPlug,
  coolantFlush,
  tireChange,
  batteryService,
  custom,
}

extension MaintenanceTypeX on MaintenanceType {
  String get label {
    switch (this) {
      case MaintenanceType.oilChange:
        return 'Oil Change';
      case MaintenanceType.chainLube:
        return 'Chain Lube';
      case MaintenanceType.brakeService:
        return 'Brake Service';
      case MaintenanceType.airFilter:
        return 'Air Filter';
      case MaintenanceType.sparkPlug:
        return 'Spark Plug';
      case MaintenanceType.coolantFlush:
        return 'Coolant Flush';
      case MaintenanceType.tireChange:
        return 'Tire Change';
      case MaintenanceType.batteryService:
        return 'Battery Service';
      case MaintenanceType.custom:
        return 'Custom';
    }
  }
}

enum ExpenseCategory {
  insurance,
  tax,
  tyres,
  parking,
  tolls,
  fines,
  gear,
  cleaning,
  other;

  String get label => switch (this) {
    ExpenseCategory.insurance => 'Insurance',
    ExpenseCategory.tax => 'Tax',
    ExpenseCategory.tyres => 'Tyres',
    ExpenseCategory.parking => 'Parking',
    ExpenseCategory.tolls => 'Tolls',
    ExpenseCategory.fines => 'Fines',
    ExpenseCategory.gear => 'Riding gear',
    ExpenseCategory.cleaning => 'Cleaning',
    ExpenseCategory.other => 'Other cost',
  };
}

enum DocumentType {
  insurance,
  registration,
  taxToken,
  fitness,
  licence,
  other;

  String get label => switch (this) {
    DocumentType.insurance => 'Insurance',
    DocumentType.registration => 'Registration',
    DocumentType.taxToken => 'Tax token',
    DocumentType.fitness => 'Fitness certificate',
    DocumentType.licence => 'Riding licence',
    DocumentType.other => 'Other paper',
  };
}

/// Appearance follows the system by default; riders can pin light or dark.
enum AppThemeMode { system, light, dark }

/// Legacy colour presets, kept only so older settings and backups parse.
enum AppThemePreset {
  midnightTeal,
  oceanLight,
  forestMist,
  sunsetSand,
  royalIndigo,
  roseBlush,
  volcanicAsh,
  arcticBlue,
  emeraldNight,
  citrusPop,
  lavenderHaze,
  graphiteMono,
  iconEmberTeal,
  iconTealEmber,
  lavenderBloom,
  lavenderNight,
  mintDaybreak,
}
