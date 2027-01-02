import 'bike_note.dart';
import 'expense.dart';
import 'fuel_log_entry.dart';
import 'maintenance_entry.dart';

/// One row of the Log tab, whatever kind of record it came from.
sealed class TimelineItem {
  const TimelineItem();

  String get id;
  DateTime get date;

  /// Money spent, or null when the record has no cost.
  double? get cost;

  /// Lower-cased text the search field matches against, already localized by
  /// the caller where needed.
  Iterable<String?> get searchable;
}

class FuelItem extends TimelineItem {
  const FuelItem(this.entry);
  final FuelLogEntry entry;
  @override
  String get id => entry.id;
  @override
  DateTime get date => entry.date;
  @override
  double get cost => entry.totalCost;
  @override
  Iterable<String?> get searchable => [
    entry.stationName,
    entry.notes,
    entry.odometer.toStringAsFixed(0),
  ];
}

class ServiceItem extends TimelineItem {
  const ServiceItem(this.entry);
  final MaintenanceEntry entry;
  @override
  String get id => entry.id;
  @override
  DateTime get date => entry.date;
  @override
  double? get cost => entry.cost;
  @override
  Iterable<String?> get searchable => [
    entry.title,
    entry.notes,
    entry.workshop,
    entry.parts,
    entry.odometer.toStringAsFixed(0),
  ];
}

class ExpenseItem extends TimelineItem {
  const ExpenseItem(this.expense);
  final Expense expense;
  @override
  String get id => expense.id;
  @override
  DateTime get date => expense.date;
  @override
  double get cost => expense.amount;
  @override
  Iterable<String?> get searchable => [expense.category.label, expense.note];
}

class NoteItem extends TimelineItem {
  const NoteItem(this.note);
  final BikeNote note;
  @override
  String get id => note.id;
  @override
  DateTime get date => note.date;
  @override
  double? get cost => null;
  @override
  Iterable<String?> get searchable => [
    note.text,
    note.odometer?.toStringAsFixed(0),
  ];
}
