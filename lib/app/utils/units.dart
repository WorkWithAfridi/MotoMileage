import '../constants.dart';
import '../models/bike.dart';
import 'formatters.dart';

/// Formats figures in one bike's units. The symbols are international, so
/// they are not translated.
class Units {
  const Units({required this.distanceUnitKind, required this.fuelUnitKind});

  factory Units.of(Bike? bike) => Units(
    distanceUnitKind: bike?.distanceUnit ?? DistanceUnit.km,
    fuelUnitKind: bike?.fuelUnit ?? FuelUnit.liters,
  );

  final DistanceUnit distanceUnitKind;
  final FuelUnit fuelUnitKind;

  String get distanceUnit =>
      distanceUnitKind == DistanceUnit.miles ? 'mi' : 'km';
  String get fuelUnit => fuelUnitKind == FuelUnit.gallons ? 'gal' : 'L';
  String get mileageUnit => '$distanceUnit/$fuelUnit';

  String number(double value, [int precision = 0]) =>
      AppFormatters.number(value, precision: precision);

  String distance(double value) => '${number(value)} $distanceUnit';
  String fuel(double value) => '${number(value, 2)} $fuelUnit';
  String mileage(double value) => '${number(value, 1)} $mileageUnit';

  /// Presets are written in kilometres.
  double fromKilometres(double value) => distanceUnitKind == DistanceUnit.miles
      ? (value * 0.621371 / 100).round() * 100
      : value;
}
