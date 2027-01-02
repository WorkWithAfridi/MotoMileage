import 'dart:convert';

import '../constants.dart';
import '../models/app_settings.dart';
import '../models/bike.dart';
import '../models/bike_document.dart';
import '../models/bike_note.dart';
import '../models/expense.dart';
import '../models/fuel_log_entry.dart';
import '../models/maintenance_entry.dart';
import '../models/service_schedule.dart';
import 'local_storage_service.dart';

/// Why a file cannot be restored. [message] is a translation key.
class BackupException implements Exception {
  const BackupException(this.message);

  static const unreadable = BackupException('This file is not a backup.');
  static const empty = BackupException('This backup has no bikes in it.');
  static const damaged = BackupException(
    'This backup is damaged, so nothing was changed.',
  );
  static const tooNew = BackupException(
    'This backup was made by a newer version of Moto Mileage.',
  );

  final String message;

  @override
  String toString() => 'BackupException: $message';
}

/// A backup that was read and checked but not applied yet.
class BackupPreview {
  const BackupPreview._({
    required this.bikes,
    required this.fuelLogs,
    required this.services,
    required this.others,
    required Map<String, String> values,
  }) : _values = values;

  final int bikes;
  final int fuelLogs;
  final int services;

  /// Costs, notes and papers.
  final int others;
  final Map<String, String> _values;
}

class BackupService {
  BackupService(this._storage);

  /// 1 (no version field): bikes, settings, fuel and maintenance.
  /// 2: adds schedules, expenses, notes and documents.
  static const version = 2;

  final LocalStorageService _storage;

  /// Section name in the file → (storage key, record check).
  static final _sections =
      <String, (String Function(String), void Function(Map<String, dynamic>))>{
        'fuelLogs': (StorageKeys.fuelLogs, FuelLogEntry.fromMap),
        'maintenance': (StorageKeys.maintenance, MaintenanceEntry.fromMap),
        'schedules': (StorageKeys.schedules, ServiceSchedule.fromMap),
        'expenses': (StorageKeys.expenses, Expense.fromMap),
        'notes': (StorageKeys.notes, BikeNote.fromMap),
        'documents': (StorageKeys.documents, BikeDocument.fromMap),
      };

  String exportBackupJson() {
    final bikes = _storage.getJsonList(StorageKeys.bikes);
    final ids = [for (final bike in bikes) bike['id'] as String];
    return const JsonEncoder.withIndent('  ').convert({
      'app': 'motomileage',
      'version': version,
      StorageKeys.bikes: bikes,
      StorageKeys.activeBikeId: _storage.getString(StorageKeys.activeBikeId),
      StorageKeys.settings: _storage.getJsonMap(StorageKeys.settings),
      for (final MapEntry(key: name, value: (keyOf, _)) in _sections.entries)
        name: {
          for (final id in ids)
            // A missing list stays missing: for schedules that means "derive
            // them from the history", which an empty list would prevent.
            if (_storage.getString(keyOf(id)) != null)
              id: _storage.getJsonList(keyOf(id)),
        },
    });
  }

  /// Reads and checks every record without touching stored data.
  BackupPreview read(String content) {
    final Object? decoded;
    try {
      // Editors on Windows may add a byte order mark.
      decoded = jsonDecode(content.replaceFirst('\uFEFF', '').trim());
    } on FormatException {
      throw BackupException.unreadable;
    }
    if (decoded is! Map<String, dynamic> ||
        decoded[StorageKeys.bikes] is! List) {
      throw BackupException.unreadable;
    }
    final fileVersion = decoded['version'] ?? 1;
    if (fileVersion is! int) throw BackupException.damaged;
    if (fileVersion > version) throw BackupException.tooNew;

    final bikes = _records(decoded[StorageKeys.bikes], Bike.fromMap);
    if (bikes.isEmpty) throw BackupException.empty;
    final ids = [for (final bike in bikes) bike['id'] as String];
    if (ids.toSet().length != ids.length) throw BackupException.damaged;

    final active = decoded[StorageKeys.activeBikeId];
    final values = <String, String>{
      StorageKeys.bikes: jsonEncode(bikes),
      StorageKeys.activeBikeId: ids.contains(active)
          ? active as String
          : ids.first,
    };

    final settings = decoded[StorageKeys.settings];
    if (settings != null) {
      if (settings is! Map<String, dynamic>) throw BackupException.damaged;
      _check(() => AppSettings.fromMap(settings));
      values[StorageKeys.settings] = jsonEncode(settings);
    }

    final counts = <String, int>{};
    for (final MapEntry(key: name, value: (keyOf, check))
        in _sections.entries) {
      final section = decoded[name];
      if (section == null) continue;
      if (section is! Map<String, dynamic>) throw BackupException.damaged;
      for (final id in ids) {
        if (section[id] == null) continue;
        final records = _records(section[id], check);
        values[keyOf(id)] = jsonEncode(records);
        if (name != 'schedules') {
          counts[name] = (counts[name] ?? 0) + records.length;
        }
      }
    }

    return BackupPreview._(
      bikes: bikes.length,
      fuelLogs: counts['fuelLogs'] ?? 0,
      services: counts['maintenance'] ?? 0,
      others:
          (counts['expenses'] ?? 0) +
          (counts['notes'] ?? 0) +
          (counts['documents'] ?? 0),
      values: values,
    );
  }

  /// Replaces everything in one step, or changes nothing if writing fails.
  Future<void> restore(BackupPreview preview) {
    final seen = _storage.getString(StorageKeys.onboardingSeen);
    final settings = _storage.getString(StorageKeys.settings);
    return _storage.replaceAll({
      // A backup without settings keeps the ones on this phone.
      StorageKeys.settings: ?settings,
      StorageKeys.onboardingSeen: ?seen,
      ...preview._values,
    });
  }

  List<Map<String, dynamic>> _records(
    Object? raw,
    void Function(Map<String, dynamic>) check,
  ) {
    if (raw is! List) throw BackupException.damaged;
    return [
      for (final item in raw)
        if (item is Map<String, dynamic>)
          () {
            _check(() => check(item));
            // `fromMap` falls back to today for an unreadable date. That is
            // kind when opening the app and wrong when importing a file.
            for (final field in ['date', 'expiry', 'startDate']) {
              final value = item[field];
              if (value != null && DateTime.tryParse('$value') == null) {
                throw BackupException.damaged;
              }
            }
            return item;
          }()
        else
          throw BackupException.damaged,
    ];
  }

  void _check(void Function() read) {
    try {
      read();
    } on TypeError {
      throw BackupException.damaged;
    } on FormatException {
      throw BackupException.damaged;
    }
  }
}
