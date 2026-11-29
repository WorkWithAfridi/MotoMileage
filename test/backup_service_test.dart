import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:motomileage/app/constants.dart';
import 'package:motomileage/app/models/app_settings.dart';
import 'package:motomileage/app/models/bike.dart';
import 'package:motomileage/app/services/backup_service.dart';
import 'package:motomileage/app/services/local_storage_service.dart';

/// Regression coverage for the unchanged backup payload format.
void main() {
  late _MemoryStorage storage;
  late BackupService service;

  final bike = Bike(
    id: 'bike_a',
    name: 'Commuter',
    manufacturer: 'Yamaha',
    model: 'R15M',
    year: 2023,
    distanceUnit: DistanceUnit.km,
    fuelUnit: FuelUnit.liters,
    createdAt: DateTime(2026, 1, 1),
  );

  setUp(() {
    storage = _MemoryStorage();
    service = BackupService(storage);
  });

  Future<void> seed() async {
    await storage.setJsonList(StorageKeys.bikes, [bike.toMap()]);
    await storage.setString(StorageKeys.activeBikeId, bike.id);
    await storage.setJsonMap(
      StorageKeys.settings,
      AppSettings.defaults.copyWith(currencySymbol: 'BDT').toMap(),
    );
    await storage.setJsonList(StorageKeys.fuelLogs(bike.id), [
      {
        'id': 'fuel_1',
        'bikeId': bike.id,
        'odometer': 100.0,
        'fuelQuantity': 10.0,
        'totalCost': 50.0,
        'date': DateTime(2026, 1, 1).toIso8601String(),
      },
    ]);
    await storage.setJsonList(StorageKeys.maintenance(bike.id), [
      {
        'id': 'service_1',
        'bikeId': bike.id,
        'type': MaintenanceType.oilChange.name,
        'odometer': 200.0,
        'date': DateTime(2026, 2, 1).toIso8601String(),
      },
    ]);
  }

  test('export contains all five payload keys and bike-scoped data', () async {
    await seed();

    final decoded =
        jsonDecode(service.exportBackupJson()) as Map<String, dynamic>;

    expect(decoded[StorageKeys.bikes], isA<List>());
    expect(decoded[StorageKeys.activeBikeId], bike.id);
    expect(decoded[StorageKeys.settings], isA<Map>());
    expect((decoded['fuelLogs'] as Map)[bike.id], isA<List>());
    expect((decoded['maintenance'] as Map)[bike.id], isA<List>());
  });

  test('restore round-trips bikes, settings and bike-scoped data', () async {
    await seed();
    final json = service.exportBackupJson();

    await storage.clear();
    expect(storage.getKeys(), isEmpty);

    await service.restoreBackupJson(json);

    expect(
      Bike.fromMap(storage.getJsonList(StorageKeys.bikes).single).id,
      bike.id,
    );
    expect(storage.getString(StorageKeys.activeBikeId), bike.id);
    expect(
      AppSettings.fromMap(
        storage.getJsonMap(StorageKeys.settings)!,
      ).currencySymbol,
      'BDT',
    );
    expect(
      storage.getJsonList(StorageKeys.fuelLogs(bike.id)).single['id'],
      'fuel_1',
    );
    expect(
      storage.getJsonList(StorageKeys.maintenance(bike.id)).single['id'],
      'service_1',
    );
  });

  test(
    'invalid payload is rejected with the documented FormatException',
    () async {
      expect(
        () => service.restoreBackupJson('[]'),
        throwsA(isA<FormatException>()),
      );
    },
  );
}

class _MemoryStorage extends LocalStorageService {
  final Map<String, String> _store = {};

  @override
  String? getString(String key) => _store[key];

  @override
  Future<void> setString(String key, String value) async {
    _store[key] = value;
  }

  @override
  Future<void> clear() async {
    _store.clear();
  }
}
