import '../constants.dart';
import '../design_system/theme/theme_palettes.dart';

class AppSettings {
  const AppSettings({
    required this.currencySymbol,
    required this.decimalPrecision,
    required this.defaultDistanceUnit,
    required this.defaultFuelUnit,
    required this.refillReminderInterval,
    required this.themePreset,
    this.themeMode = AppThemeMode.system,
    this.languageCode,
    this.serviceReminders = false,
    this.documentReminders = false,
    this.odometerCheckIn = false,
  });

  final String currencySymbol;
  final int decimalPrecision;
  final DistanceUnit defaultDistanceUnit;
  final FuelUnit defaultFuelUnit;

  /// Unused since 3.0 (the range estimate replaced it). Kept so older
  /// settings and backups round-trip.
  final double refillReminderInterval;
  final AppThemePreset themePreset;
  final AppThemeMode themeMode;
  final String? languageCode;

  /// Notifications are opt-in; permission is asked when one is turned on.
  final bool serviceReminders;
  final bool documentReminders;
  final bool odometerCheckIn;

  bool get anyReminder =>
      serviceReminders || documentReminders || odometerCheckIn;

  static const defaults = AppSettings(
    currencySymbol: 'USD',
    decimalPrecision: 2,
    defaultDistanceUnit: DistanceUnit.km,
    defaultFuelUnit: FuelUnit.liters,
    refillReminderInterval: 250,
    themePreset: AppThemePreset.volcanicAsh,
    themeMode: AppThemeMode.system,
    languageCode: null,
  );

  AppSettings copyWith({
    String? currencySymbol,
    int? decimalPrecision,
    DistanceUnit? defaultDistanceUnit,
    FuelUnit? defaultFuelUnit,
    double? refillReminderInterval,
    AppThemePreset? themePreset,
    AppThemeMode? themeMode,
    String? languageCode,
    bool clearLanguageCode = false,
    bool? serviceReminders,
    bool? documentReminders,
    bool? odometerCheckIn,
  }) {
    return AppSettings(
      currencySymbol: currencySymbol ?? this.currencySymbol,
      decimalPrecision: decimalPrecision ?? this.decimalPrecision,
      defaultDistanceUnit: defaultDistanceUnit ?? this.defaultDistanceUnit,
      defaultFuelUnit: defaultFuelUnit ?? this.defaultFuelUnit,
      refillReminderInterval:
          refillReminderInterval ?? this.refillReminderInterval,
      themePreset: themePreset ?? this.themePreset,
      themeMode: themeMode ?? this.themeMode,
      languageCode: clearLanguageCode
          ? null
          : languageCode ?? this.languageCode,
      serviceReminders: serviceReminders ?? this.serviceReminders,
      documentReminders: documentReminders ?? this.documentReminders,
      odometerCheckIn: odometerCheckIn ?? this.odometerCheckIn,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'currencySymbol': currencySymbol,
      'decimalPrecision': decimalPrecision,
      'defaultDistanceUnit': defaultDistanceUnit.name,
      'defaultFuelUnit': defaultFuelUnit.name,
      'refillReminderInterval': refillReminderInterval,
      'themePreset': themePreset.name,
      'themeMode': themeMode.name,
      'languageCode': languageCode,
      'serviceReminders': serviceReminders,
      'documentReminders': documentReminders,
      'odometerCheckIn': odometerCheckIn,
    };
  }

  factory AppSettings.fromMap(Map<String, dynamic> map) {
    final legacyDarkMode = map['darkMode'] as bool?;
    final themePreset = _parseThemePreset(
      map['themePreset'] as String?,
      legacyDarkMode: legacyDarkMode,
    );

    return AppSettings(
      currencySymbol:
          map['currencySymbol'] as String? ?? defaults.currencySymbol,
      decimalPrecision:
          (map['decimalPrecision'] as num?)?.toInt() ??
          defaults.decimalPrecision,
      defaultDistanceUnit: DistanceUnit.values.firstWhere(
        (value) => value.name == map['defaultDistanceUnit'],
        orElse: () => defaults.defaultDistanceUnit,
      ),
      defaultFuelUnit: FuelUnit.values.firstWhere(
        (value) => value.name == map['defaultFuelUnit'],
        orElse: () => defaults.defaultFuelUnit,
      ),
      refillReminderInterval:
          (map['refillReminderInterval'] as num?)?.toDouble() ??
          defaults.refillReminderInterval,
      themePreset: themePreset,
      themeMode: _parseThemeMode(
        map['themeMode'] as String?,
        legacyPreset: map['themePreset'] == null ? null : themePreset,
        legacyDarkMode: legacyDarkMode,
      ),
      languageCode: map['languageCode'] as String?,
      serviceReminders: map['serviceReminders'] as bool? ?? false,
      documentReminders: map['documentReminders'] as bool? ?? false,
      odometerCheckIn: map['odometerCheckIn'] as bool? ?? false,
    );
  }

  static AppThemePreset _parseThemePreset(
    String? value, {
    required bool? legacyDarkMode,
  }) {
    if (value != null) {
      return AppThemePreset.values.firstWhere(
        (item) => item.name == value,
        orElse: () => defaults.themePreset,
      );
    }

    if (legacyDarkMode != null) {
      return legacyDarkMode
          ? AppThemePreset.arcticBlue
          : AppThemePreset.oceanLight;
    }

    return defaults.themePreset;
  }

  /// Settings saved before the Studio redesign have no mode. Keep the
  /// brightness of the rider's old preset so the app doesn't flip on update;
  /// fresh installs (no preset either) follow the system.
  static AppThemeMode _parseThemeMode(
    String? value, {
    required AppThemePreset? legacyPreset,
    required bool? legacyDarkMode,
  }) {
    if (value != null) {
      return AppThemeMode.values.firstWhere(
        (item) => item.name == value,
        orElse: () => defaults.themeMode,
      );
    }
    if (legacyPreset != null) {
      return ThemeIdentities.of(legacyPreset).isDark
          ? AppThemeMode.dark
          : AppThemeMode.light;
    }
    if (legacyDarkMode != null) {
      return legacyDarkMode ? AppThemeMode.dark : AppThemeMode.light;
    }
    return defaults.themeMode;
  }
}
