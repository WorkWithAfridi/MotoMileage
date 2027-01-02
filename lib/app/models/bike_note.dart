/// A dated note, an odometer reading, or both.
class BikeNote {
  const BikeNote({
    required this.id,
    required this.bikeId,
    required this.date,
    this.text,
    this.odometer,
  });

  final String id;
  final String bikeId;
  final DateTime date;
  final String? text;
  final double? odometer;

  Map<String, dynamic> toMap() => {
    'id': id,
    'bikeId': bikeId,
    'date': date.toIso8601String(),
    'text': text,
    'odometer': odometer,
  };

  factory BikeNote.fromMap(Map<String, dynamic> map) => BikeNote(
    id: map['id'] as String,
    bikeId: map['bikeId'] as String,
    date: DateTime.tryParse(map['date'] as String? ?? '') ?? DateTime.now(),
    text: map['text'] as String?,
    odometer: (map['odometer'] as num?)?.toDouble(),
  );
}
