import '../constants.dart';

String serviceKeyOf(MaintenanceType type, String? customType) {
  if (type != MaintenanceType.custom) return type.name;
  return 'custom:${(customType ?? '').trim().toLowerCase()}';
}

class MaintenanceEntry {
  MaintenanceEntry({
    required this.id,
    required this.bikeId,
    required this.type,
    this.customType,
    required this.odometer,
    required this.date,
    this.notes,
    this.nextDueOdometer,
    this.cost,
    this.workshop,
    this.parts,
  });

  final String id;
  final String bikeId;
  final MaintenanceType type;
  final String? customType;
  final double odometer;
  final DateTime date;
  final String? notes;
  final double? nextDueOdometer;
  final double? cost;
  final String? workshop;
  final String? parts;

  /// Entries with the same key are the same recurring job.
  String get serviceKey => serviceKeyOf(type, customType);

  String get title {
    final custom = customType?.trim() ?? '';
    return type == MaintenanceType.custom && custom.isNotEmpty
        ? custom
        : type.label;
  }

  MaintenanceEntry copyWith({
    String? id,
    String? bikeId,
    MaintenanceType? type,
    String? customType,
    bool clearCustomType = false,
    double? odometer,
    DateTime? date,
    String? notes,
    bool clearNotes = false,
    double? nextDueOdometer,
    bool clearNextDueOdometer = false,
    double? cost,
    bool clearCost = false,
    String? workshop,
    bool clearWorkshop = false,
    String? parts,
    bool clearParts = false,
  }) {
    return MaintenanceEntry(
      id: id ?? this.id,
      bikeId: bikeId ?? this.bikeId,
      type: type ?? this.type,
      customType: clearCustomType ? null : customType ?? this.customType,
      odometer: odometer ?? this.odometer,
      date: date ?? this.date,
      notes: clearNotes ? null : notes ?? this.notes,
      nextDueOdometer: clearNextDueOdometer
          ? null
          : nextDueOdometer ?? this.nextDueOdometer,
      cost: clearCost ? null : cost ?? this.cost,
      workshop: clearWorkshop ? null : workshop ?? this.workshop,
      parts: clearParts ? null : parts ?? this.parts,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'bikeId': bikeId,
      'type': type.name,
      'customType': customType,
      'odometer': odometer,
      'date': date.toIso8601String(),
      'notes': notes,
      'nextDueOdometer': nextDueOdometer,
      'cost': cost,
      'workshop': workshop,
      'parts': parts,
    };
  }

  factory MaintenanceEntry.fromMap(Map<String, dynamic> map) {
    return MaintenanceEntry(
      id: map['id'] as String,
      bikeId: map['bikeId'] as String,
      type: MaintenanceType.values.firstWhere(
        (value) => value.name == map['type'],
        orElse: () => MaintenanceType.custom,
      ),
      customType: map['customType'] as String?,
      odometer: (map['odometer'] as num).toDouble(),
      date: DateTime.tryParse(map['date'] as String? ?? '') ?? DateTime.now(),
      notes: map['notes'] as String?,
      nextDueOdometer: (map['nextDueOdometer'] as num?)?.toDouble(),
      cost: (map['cost'] as num?)?.toDouble(),
      workshop: map['workshop'] as String?,
      parts: map['parts'] as String?,
    );
  }
}
