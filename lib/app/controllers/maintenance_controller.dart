import 'package:get/get.dart';
import 'package:uuid/uuid.dart';

import '../constants.dart';
import '../models/maintenance_entry.dart';
import '../models/service_schedule.dart';
import '../repositories/maintenance_repository.dart';
import '../utils/text_utils.dart';
import 'bike_controller.dart';

/// Service history and schedules of the active bike. Due state is derived in
/// `DashboardController.services`, never stored.
class MaintenanceController extends GetxController {
  MaintenanceController(this._repository, this._bikeController);

  final MaintenanceRepository _repository;
  final BikeController _bikeController;
  final Uuid _uuid = const Uuid();

  final RxList<MaintenanceEntry> entries = <MaintenanceEntry>[].obs;
  final RxList<ServiceSchedule> schedules = <ServiceSchedule>[].obs;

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
      schedules.clear();
      return;
    }

    final loaded = _repository.loadEntries(bikeId);
    _sortNewestFirst(loaded);
    final stored = _repository.loadSchedules(bikeId);
    final plans = stored ?? ServiceSchedule.fromHistory(bikeId, loaded);
    entries.assignAll(loaded);
    schedules.assignAll(plans);
    // First load after the update: keep the intervals the old data implied.
    if (stored == null && plans.isNotEmpty) {
      await _repository.saveSchedules(bikeId, plans);
    }
  }

  ServiceSchedule? scheduleFor(MaintenanceType type, String? customType) {
    final key = serviceKeyOf(type, customType);
    return schedules.firstWhereOrNull((plan) => plan.serviceKey == key);
  }

  /// Returns the new entry's id so a quick log can be undone.
  Future<String?> addEntry({
    required MaintenanceType type,
    String? customType,
    required double odometer,
    DateTime? date,
    String? notes,
    double? nextDueOdometer,
    double? cost,
    String? workshop,
    String? parts,
  }) async {
    final bikeId = _bikeController.activeBikeId.value;
    if (bikeId == null) return null;

    final entry = MaintenanceEntry(
      id: _uuid.v4(),
      bikeId: bikeId,
      type: type,
      customType: type == MaintenanceType.custom
          ? emptyToNull(customType)
          : null,
      odometer: odometer,
      date: date ?? DateTime.now(),
      notes: emptyToNull(notes),
      nextDueOdometer: nextDueOdometer,
      cost: cost,
      workshop: emptyToNull(workshop),
      parts: emptyToNull(parts),
    );
    entries.add(entry);
    await _persistEntries(bikeId);
    return entry.id;
  }

  Future<void> updateEntry({
    required String id,
    required MaintenanceType type,
    String? customType,
    required double odometer,
    required DateTime date,
    String? notes,
    double? nextDueOdometer,
    double? cost,
    String? workshop,
    String? parts,
  }) async {
    final bikeId = _bikeController.activeBikeId.value;
    if (bikeId == null) return;
    final index = entries.indexWhere((entry) => entry.id == id);
    if (index == -1) return;

    final custom = type == MaintenanceType.custom
        ? emptyToNull(customType)
        : null;
    entries[index] = entries[index].copyWith(
      type: type,
      customType: custom,
      clearCustomType: custom == null,
      odometer: odometer,
      date: date,
      notes: emptyToNull(notes),
      clearNotes: emptyToNull(notes) == null,
      nextDueOdometer: nextDueOdometer,
      clearNextDueOdometer: nextDueOdometer == null,
      cost: cost,
      clearCost: cost == null,
      workshop: emptyToNull(workshop),
      clearWorkshop: emptyToNull(workshop) == null,
      parts: emptyToNull(parts),
      clearParts: emptyToNull(parts) == null,
    );
    await _persistEntries(bikeId);
  }

  Future<void> deleteEntry(String id) async {
    final bikeId = _bikeController.activeBikeId.value;
    if (bikeId == null) return;
    entries.removeWhere((entry) => entry.id == id);
    await _persistEntries(bikeId);
  }

  /// Sets how often a job repeats. Clearing both intervals removes the plan
  /// and leaves the history alone.
  Future<void> saveSchedule({
    required MaintenanceType type,
    String? customType,
    double? intervalDistance,
    int? intervalMonths,
    bool reminder = true,
    double? currentOdometer,
  }) async {
    final bikeId = _bikeController.activeBikeId.value;
    if (bikeId == null) return;
    final custom = type == MaintenanceType.custom
        ? emptyToNull(customType)
        : null;
    final existing = scheduleFor(type, custom);
    final plan = ServiceSchedule(
      id: existing?.id ?? _uuid.v4(),
      bikeId: bikeId,
      type: type,
      customType: custom,
      intervalDistance: (intervalDistance ?? 0) > 0 ? intervalDistance : null,
      intervalMonths: (intervalMonths ?? 0) > 0 ? intervalMonths : null,
      reminder: reminder,
      startOdometer: existing?.startOdometer ?? currentOdometer,
      startDate: existing?.startDate ?? DateTime.now(),
    );
    final index = existing == null ? -1 : schedules.indexOf(existing);
    if (!plan.repeats) {
      if (index != -1) schedules.removeAt(index);
    } else if (index == -1) {
      schedules.add(plan);
    } else {
      schedules[index] = plan;
    }
    await _repository.saveSchedules(bikeId, schedules);
  }

  Future<void> deleteSchedule(String serviceKey) async {
    final bikeId = _bikeController.activeBikeId.value;
    if (bikeId == null) return;
    schedules.removeWhere((plan) => plan.serviceKey == serviceKey);
    await _repository.saveSchedules(bikeId, schedules);
  }

  Future<void> _persistEntries(String bikeId) async {
    _sortNewestFirst(entries);
    entries.refresh();
    await _repository.saveEntries(bikeId, entries);
  }

  void _sortNewestFirst(List<MaintenanceEntry> items) {
    items.sort((a, b) => compareServiceEntries(b, a));
  }
}
