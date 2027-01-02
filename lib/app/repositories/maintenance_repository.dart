import '../constants.dart';
import '../models/maintenance_entry.dart';
import '../models/service_schedule.dart';
import '../services/local_storage_service.dart';

class MaintenanceRepository {
  MaintenanceRepository(this._storage);

  final LocalStorageService _storage;

  List<MaintenanceEntry> loadEntries(String bikeId) {
    final raw = _storage.getJsonList(StorageKeys.maintenance(bikeId));
    return raw.map(MaintenanceEntry.fromMap).toList();
  }

  Future<void> saveEntries(String bikeId, List<MaintenanceEntry> entries) {
    final payload = entries.map((entry) => entry.toMap()).toList();
    return _storage.setJsonList(StorageKeys.maintenance(bikeId), payload);
  }

  /// Null when this bike has never had schedules stored: data from before 3.0,
  /// where the caller derives them from the service history once.
  List<ServiceSchedule>? loadSchedules(String bikeId) {
    final key = StorageKeys.schedules(bikeId);
    if (_storage.getString(key) == null) return null;
    return _storage.getJsonList(key).map(ServiceSchedule.fromMap).toList();
  }

  Future<void> saveSchedules(String bikeId, List<ServiceSchedule> schedules) {
    return _storage.setJsonList(
      StorageKeys.schedules(bikeId),
      schedules.map((item) => item.toMap()).toList(),
    );
  }

  /// Stored schedules, or the ones implied by an older history.
  List<ServiceSchedule> schedulesOf(String bikeId) =>
      loadSchedules(bikeId) ??
      ServiceSchedule.fromHistory(bikeId, loadEntries(bikeId));
}
