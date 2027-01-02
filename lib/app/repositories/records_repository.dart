import '../constants.dart';
import '../models/bike_document.dart';
import '../models/bike_note.dart';
import '../models/expense.dart';
import '../services/local_storage_service.dart';

/// Costs, notes and papers of one bike.
class RecordsRepository {
  RecordsRepository(this._storage);

  final LocalStorageService _storage;

  List<Expense> loadExpenses(String bikeId) => _storage
      .getJsonList(StorageKeys.expenses(bikeId))
      .map(Expense.fromMap)
      .toList();

  Future<void> saveExpenses(String bikeId, List<Expense> items) =>
      _storage.setJsonList(
        StorageKeys.expenses(bikeId),
        items.map((item) => item.toMap()).toList(),
      );

  List<BikeNote> loadNotes(String bikeId) => _storage
      .getJsonList(StorageKeys.notes(bikeId))
      .map(BikeNote.fromMap)
      .toList();

  Future<void> saveNotes(String bikeId, List<BikeNote> items) =>
      _storage.setJsonList(
        StorageKeys.notes(bikeId),
        items.map((item) => item.toMap()).toList(),
      );

  List<BikeDocument> loadDocuments(String bikeId) => _storage
      .getJsonList(StorageKeys.documents(bikeId))
      .map(BikeDocument.fromMap)
      .toList();

  Future<void> saveDocuments(String bikeId, List<BikeDocument> items) =>
      _storage.setJsonList(
        StorageKeys.documents(bikeId),
        items.map((item) => item.toMap()).toList(),
      );
}
