import '../constants.dart';

/// Money spent on the bike that is neither fuel nor a service.
class Expense {
  const Expense({
    required this.id,
    required this.bikeId,
    required this.category,
    required this.amount,
    required this.date,
    this.note,
  });

  final String id;
  final String bikeId;
  final ExpenseCategory category;
  final double amount;
  final DateTime date;
  final String? note;

  Map<String, dynamic> toMap() => {
    'id': id,
    'bikeId': bikeId,
    'category': category.name,
    'amount': amount,
    'date': date.toIso8601String(),
    'note': note,
  };

  factory Expense.fromMap(Map<String, dynamic> map) => Expense(
    id: map['id'] as String,
    bikeId: map['bikeId'] as String,
    category: ExpenseCategory.values.firstWhere(
      (value) => value.name == map['category'],
      orElse: () => ExpenseCategory.other,
    ),
    amount: (map['amount'] as num).toDouble(),
    date: DateTime.tryParse(map['date'] as String? ?? '') ?? DateTime.now(),
    note: map['note'] as String?,
  );
}
