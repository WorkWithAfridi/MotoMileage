import 'package:get/get.dart';
import 'package:uuid/uuid.dart';

import '../constants.dart';
import '../models/bike_document.dart';
import '../models/bike_note.dart';
import '../models/expense.dart';
import '../repositories/records_repository.dart';
import '../utils/text_utils.dart';
import 'bike_controller.dart';

/// Costs, notes and papers of the active bike. Passing an [id] to a save
/// method edits that record; leaving it out adds a new one.
class RecordsController extends GetxController {
  RecordsController(this._repository, this._bikeController);

  final RecordsRepository _repository;
  final BikeController _bikeController;
  final Uuid _uuid = const Uuid();

  final RxList<Expense> expenses = <Expense>[].obs;
  final RxList<BikeNote> notes = <BikeNote>[].obs;
  final RxList<BikeDocument> documents = <BikeDocument>[].obs;

  @override
  void onInit() {
    super.onInit();
    ever<String?>(_bikeController.activeBikeId, _loadForBike);
    reloadActiveBike();
  }

  Future<void> reloadActiveBike() =>
      _loadForBike(_bikeController.activeBikeId.value);

  Future<void> _loadForBike(String? bikeId) async {
    expenses.assignAll(
      bikeId == null ? const [] : _repository.loadExpenses(bikeId),
    );
    notes.assignAll(bikeId == null ? const [] : _repository.loadNotes(bikeId));
    documents.assignAll(
      bikeId == null ? const [] : _sorted(_repository.loadDocuments(bikeId)),
    );
  }

  Future<void> saveExpense({
    String? id,
    required ExpenseCategory category,
    required double amount,
    required DateTime date,
    String? note,
  }) async {
    final bikeId = _bikeController.activeBikeId.value;
    if (bikeId == null) return;
    _upsert(
      expenses,
      Expense(
        id: id ?? _uuid.v4(),
        bikeId: bikeId,
        category: category,
        amount: amount,
        date: date,
        note: emptyToNull(note),
      ),
      (item) => item.id,
    );
    await _repository.saveExpenses(bikeId, expenses);
  }

  Future<void> deleteExpense(String id) async {
    final bikeId = _bikeController.activeBikeId.value;
    if (bikeId == null) return;
    expenses.removeWhere((item) => item.id == id);
    await _repository.saveExpenses(bikeId, expenses);
  }

  Future<void> saveNote({
    String? id,
    required DateTime date,
    String? text,
    double? odometer,
  }) async {
    final bikeId = _bikeController.activeBikeId.value;
    if (bikeId == null) return;
    _upsert(
      notes,
      BikeNote(
        id: id ?? _uuid.v4(),
        bikeId: bikeId,
        date: date,
        text: emptyToNull(text),
        odometer: odometer,
      ),
      (item) => item.id,
    );
    await _repository.saveNotes(bikeId, notes);
  }

  /// The reading a new bike starts from. That bike may not be the active one.
  Future<void> startRecord(String bikeId, double odometer) async {
    await _repository.saveNotes(bikeId, [
      BikeNote(
        id: _uuid.v4(),
        bikeId: bikeId,
        date: DateTime.now(),
        odometer: odometer,
      ),
    ]);
    if (bikeId == _bikeController.activeBikeId.value) await reloadActiveBike();
  }

  Future<void> deleteNote(String id) async {
    final bikeId = _bikeController.activeBikeId.value;
    if (bikeId == null) return;
    notes.removeWhere((item) => item.id == id);
    await _repository.saveNotes(bikeId, notes);
  }

  Future<void> saveDocument({
    String? id,
    required DocumentType type,
    String? customName,
    required DateTime expiry,
    required int reminderDays,
  }) async {
    final bikeId = _bikeController.activeBikeId.value;
    if (bikeId == null) return;
    _upsert(
      documents,
      BikeDocument(
        id: id ?? _uuid.v4(),
        bikeId: bikeId,
        type: type,
        customName: type == DocumentType.other ? emptyToNull(customName) : null,
        expiry: expiry,
        reminderDays: reminderDays,
      ),
      (item) => item.id,
    );
    documents.assignAll(_sorted(documents));
    await _repository.saveDocuments(bikeId, documents);
  }

  Future<void> deleteDocument(String id) async {
    final bikeId = _bikeController.activeBikeId.value;
    if (bikeId == null) return;
    documents.removeWhere((item) => item.id == id);
    await _repository.saveDocuments(bikeId, documents);
  }

  void _upsert<T>(RxList<T> list, T value, String Function(T) idOf) {
    final index = list.indexWhere((item) => idOf(item) == idOf(value));
    if (index == -1) {
      list.add(value);
    } else {
      list[index] = value;
    }
  }

  List<BikeDocument> _sorted(Iterable<BikeDocument> items) =>
      [...items]..sort((a, b) => a.expiry.compareTo(b.expiry));
}
