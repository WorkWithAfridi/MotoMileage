import 'package:get/get.dart';
import 'package:uuid/uuid.dart';

import '../calculations/fuel_math.dart';
import '../constants.dart';
import '../models/fuel_log_entry.dart';
import '../repositories/fuel_repository.dart';
import '../utils/text_utils.dart';
import 'bike_controller.dart';

class FuelController extends GetxController {
  FuelController(this._repository, this._bikeController);

  final FuelRepository _repository;
  final BikeController _bikeController;
  final Uuid _uuid = const Uuid();

  final RxList<FuelLogEntry> entries = <FuelLogEntry>[].obs;

  List<FuelLogEntry> get entriesNewestFirst {
    final sorted = [...entries];
    sorted.sort((a, b) {
      final byDate = b.date.compareTo(a.date);
      if (byDate != 0) {
        return byDate;
      }
      return b.odometer.compareTo(a.odometer);
    });
    return sorted;
  }

  String? get activeBikeId => _bikeController.activeBikeId.value;

  @override
  void onInit() {
    super.onInit();
    ever<String?>(_bikeController.activeBikeId, _loadForBike);
    reloadActiveBike();
  }

  Future<void> reloadActiveBike() {
    return _loadForBike(_bikeController.activeBikeId.value);
  }

  Future<void> _loadForBike(String? bikeId) async {
    if (bikeId == null) {
      entries.clear();
      return;
    }

    // Derived again on load: entries saved before 3.0 measured mileage
    // between any two refuels.
    entries.assignAll(FuelMath.withDerived(_repository.loadFuelLogs(bikeId)));
  }

  Future<void> addEntry({
    required double odometer,
    required double fuelQuantity,
    required double totalCost,
    DateTime? date,
    FuelType? fuelType,
    String? stationName,
    String? notes,
    bool isFullTank = true,
    bool missedPrevious = false,
  }) async {
    final bikeId = activeBikeId;
    if (bikeId == null) {
      return;
    }

    entries.add(
      FuelLogEntry(
        id: _uuid.v4(),
        bikeId: bikeId,
        odometer: odometer,
        fuelQuantity: fuelQuantity,
        totalCost: totalCost,
        date: date ?? DateTime.now(),
        fuelType: fuelType,
        stationName: emptyToNull(stationName),
        notes: emptyToNull(notes),
        isFullTank: isFullTank,
        missedPrevious: missedPrevious,
      ),
    );

    await _persistWithRecalculation();
  }

  Future<void> updateEntry({
    required String id,
    required double odometer,
    required double fuelQuantity,
    required double totalCost,
    required DateTime date,
    FuelType? fuelType,
    String? stationName,
    String? notes,
    bool isFullTank = true,
    bool missedPrevious = false,
  }) async {
    final index = entries.indexWhere((entry) => entry.id == id);
    if (index == -1) {
      return;
    }

    entries[index] = entries[index].copyWith(
      odometer: odometer,
      fuelQuantity: fuelQuantity,
      totalCost: totalCost,
      date: date,
      fuelType: fuelType,
      clearFuelType: fuelType == null,
      stationName: emptyToNull(stationName),
      clearStationName: emptyToNull(stationName) == null,
      notes: emptyToNull(notes),
      clearNotes: emptyToNull(notes) == null,
      isFullTank: isFullTank,
      missedPrevious: missedPrevious,
    );

    entries.refresh();
    await _persistWithRecalculation();
  }

  Future<void> deleteEntry(String id) async {
    entries.removeWhere((entry) => entry.id == id);
    await _persistWithRecalculation();
  }

  Future<void> _persistWithRecalculation() async {
    final bikeId = activeBikeId;
    if (bikeId == null) {
      return;
    }
    final recalculated = FuelMath.withDerived(entries);
    entries.assignAll(recalculated);
    await _repository.saveFuelLogs(bikeId, recalculated);
  }
}
