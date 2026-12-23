import 'package:flutter/foundation.dart';

import 'expense_category.dart';

/// A single expense entry.
@immutable
class Expense {
  const Expense({
    required this.id,
    required this.amount,
    required this.category,
    required this.date,
    this.note = '',
  });

  /// Builds a new expense with a generated id. The date is normalised to
  /// midnight so two expenses on the same day compare equal.
  factory Expense.create({
    required double amount,
    required ExpenseCategory category,
    required DateTime date,
    String note = '',
  }) {
    return Expense(
      id: _generateId(),
      amount: amount,
      category: category,
      date: dateOnly(date),
      note: note.trim(),
    );
  }

  factory Expense.fromJson(Map<String, Object?> json) {
    return Expense(
      id: json['id']! as String,
      amount: (json['amount']! as num).toDouble(),
      category: ExpenseCategory.fromName(json['category'] as String?),
      date: dateOnly(DateTime.parse(json['date']! as String)),
      note: (json['note'] as String?) ?? '',
    );
  }

  final String id;
  final double amount;
  final ExpenseCategory category;
  final DateTime date;
  final String note;

  /// First day of the month this expense belongs to.
  DateTime get monthStart => DateTime(date.year, date.month);

  bool get hasNote => note.isNotEmpty;

  Expense copyWith({
    double? amount,
    ExpenseCategory? category,
    DateTime? date,
    String? note,
  }) {
    return Expense(
      id: id,
      amount: amount ?? this.amount,
      category: category ?? this.category,
      date: date == null ? this.date : dateOnly(date),
      note: note == null ? this.note : note.trim(),
    );
  }

  Map<String, Object?> toJson() {
    return <String, Object?>{
      'id': id,
      'amount': amount,
      'category': category.name,
      'date': date.toIso8601String(),
      'note': note,
    };
  }

  /// Strips the time component, keeping the local calendar date.
  static DateTime dateOnly(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  static int _idCounter = 0;

  static String _generateId() {
    _idCounter++;
    return '${DateTime.now().microsecondsSinceEpoch}-$_idCounter';
  }

  @override
  bool operator ==(Object other) {
    return other is Expense &&
        other.id == id &&
        other.amount == amount &&
        other.category == category &&
        other.date == date &&
        other.note == note;
  }

  @override
  int get hashCode => Object.hash(id, amount, category, date, note);

  @override
  String toString() {
    return 'Expense(id: $id, amount: $amount, category: ${category.name}, '
        'date: $date, note: $note)';
  }
}
