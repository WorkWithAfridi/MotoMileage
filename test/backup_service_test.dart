import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:motomileage/app/constants.dart';
import 'package:motomileage/app/models/app_settings.dart';
import 'package:motomileage/app/models/bike.dart';
import 'package:motomileage/app/services/backup_service.dart';
import 'package:motomileage/app/services/local_storage_service.dart';

/// Backups must round-trip, stay readable across versions and never leave the
/// store half written.
void main() {
  late LocalStorageService storage;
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
    storage = LocalStorageService.memory();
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

    final preview = service.read(json);
    expect(storage.getKeys(), isEmpty, reason: 'reading must not write');
    expect((preview.bikes, preview.fuelLogs, preview.services), (1, 1, 1));
    await service.restore(preview);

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

  test('a version 1 file without the new sections still restores', () async {
    await seed();
    final old = jsonDecode(service.exportBackupJson()) as Map<String, dynamic>
      ..remove('version')
      ..remove('app')
      ..remove('schedules')
      ..remove('expenses')
      ..remove('notes')
      ..remove('documents');
    await storage.clear();
    await service.restore(service.read('\uFEFF${jsonEncode(old)}'));
    expect(storage.getJsonList(StorageKeys.fuelLogs(bike.id)), hasLength(1));
    // Missing, not empty: the app then derives schedules from the history.
    expect(storage.getString(StorageKeys.schedules(bike.id)), isNull);
  });

  test(
    'restoring removes what is not in the file but keeps onboarding',
    () async {
      await seed();
      final json = service.exportBackupJson();
      await storage.setBool(StorageKeys.onboardingSeen, true);
      await storage.setString(StorageKeys.fuelLogs('other'), '[]');
      await service.restore(service.read(json));
      expect(storage.getBool(StorageKeys.onboardingSeen), isTrue);
      expect(storage.getKeys(), isNot(contains(StorageKeys.fuelLogs('other'))));
    },
  );

  test('bad files are rejected with a reason and change nothing', () async {
    await seed();
    final before = service.exportBackupJson();
    final good = jsonDecode(before) as Map<String, dynamic>;
    String edited(void Function(Map<String, dynamic>) edit) {
      final copy = jsonDecode(before) as Map<String, dynamic>;
      edit(copy);
      return jsonEncode(copy);
    }

    final cases = {
      'not json': BackupException.unreadable,
      '[]': BackupException.unreadable,
      '{"name": "something else"}': BackupException.unreadable,
      edited((map) => map['bikes'] = <Object>[]): BackupException.empty,
      edited((map) => map['version'] = BackupService.version + 1):
          BackupException.tooNew,
      edited((map) => map['bikes'] = [good['bikes'][0], good['bikes'][0]]):
          BackupException.damaged,
      edited((map) => map['fuelLogs'][bike.id][0]['odometer'] = 'many'):
          BackupException.damaged,
      edited((map) => map['fuelLogs'][bike.id][0]['date'] = 'someday'):
          BackupException.damaged,
      edited((map) => map['maintenance'] = <Object>[]): BackupException.damaged,
    };
    for (final MapEntry(key: content, value: reason) in cases.entries) {
      expect(
        () => service.read(content),
        throwsA(same(reason)),
        reason: content.substring(0, content.length.clamp(0, 60)),
      );
    }
    expect(service.exportBackupJson(), before);
  });
}
