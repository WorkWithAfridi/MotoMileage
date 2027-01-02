import '../constants.dart';

/// Only the expiry date of a paper is stored: no numbers and no scans.
class BikeDocument {
  const BikeDocument({
    required this.id,
    required this.bikeId,
    required this.type,
    this.customName,
    required this.expiry,
    this.reminderDays = 14,
  });

  final String id;
  final String bikeId;
  final DocumentType type;
  final String? customName;
  final DateTime expiry;

  /// How many days before [expiry] the rider wants to hear about it.
  final int reminderDays;

  String get title {
    final custom = customName?.trim() ?? '';
    return type == DocumentType.other && custom.isNotEmpty
        ? custom
        : type.label;
  }

  /// Whole calendar days until [expiry]; negative once it has passed.
  int daysLeft(DateTime now) => DateTime.utc(
    expiry.year,
    expiry.month,
    expiry.day,
  ).difference(DateTime.utc(now.year, now.month, now.day)).inDays;

  Map<String, dynamic> toMap() => {
    'id': id,
    'bikeId': bikeId,
    'type': type.name,
    'customName': customName,
    'expiry': expiry.toIso8601String(),
    'reminderDays': reminderDays,
  };

  factory BikeDocument.fromMap(Map<String, dynamic> map) => BikeDocument(
    id: map['id'] as String,
    bikeId: map['bikeId'] as String,
    type: DocumentType.values.firstWhere(
      (value) => value.name == map['type'],
      orElse: () => DocumentType.other,
    ),
    customName: map['customName'] as String?,
    expiry: DateTime.parse(map['expiry'] as String),
    reminderDays: (map['reminderDays'] as num?)?.toInt() ?? 14,
  );
}
