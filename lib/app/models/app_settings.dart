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
  });

  final String currencySymbol;
  final int decimalPrecision;
  final DistanceUnit defaultDistanceUnit;
  final FuelUnit defaultFuelUnit;
  final double refillReminderInterval;
  final AppThemePreset themePreset;
  final AppThemeMode themeMode;
  final String? languageCode;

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
