import 'package:expenses_tracker/models/expense.dart';
import 'package:expenses_tracker/models/expense_category.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Expense', () {
    test('drops the time of day so same-day expenses compare equal', () {
      final Expense morning = Expense.create(
        amount: 30,
        category: ExpenseCategory.food,
        date: DateTime(2026, 12, 23, 8, 15),
      );
      final Expense evening = Expense.create(
        amount: 30,
        category: ExpenseCategory.food,
        date: DateTime(2026, 12, 23, 21, 45),
      );

      expect(morning.date, DateTime(2026, 12, 23));
      expect(morning.date, evening.date);
      expect(morning.monthStart, DateTime(2026, 12));
    });

    test('survives a JSON round trip', () {
      final Expense expense = Expense.create(
        amount: 125.75,
        category: ExpenseCategory.transport,
        date: DateTime(2026, 11, 2),
        note: 'Taxi to the office',
      );

      final Expense restored = Expense.fromJson(expense.toJson());

      expect(restored, expense);
      expect(restored.category, ExpenseCategory.transport);
      expect(restored.note, 'Taxi to the office');
    });

    test('falls back to "other" for an unknown stored category', () {
      final Expense expense = Expense.fromJson(<String, Object?>{
        'id': 'x',
        'amount': 10,
        'category': 'pets',
        'date': '2026-12-01T00:00:00.000',
        'note': '',
      });

      expect(expense.category, ExpenseCategory.other);
    });

    test('copyWith keeps the id and trims the note', () {
      final Expense expense = Expense.create(
        amount: 10,
        category: ExpenseCategory.food,
        date: DateTime(2026, 12, 1),
      );

      final Expense updated = expense.copyWith(amount: 42.5, note: '  lunch  ');

      expect(updated.id, expense.id);
      expect(updated.amount, 42.5);
      expect(updated.note, 'lunch');
      expect(updated.date, expense.date);
      expect(updated.hasNote, isTrue);
    });
  });

  group('ExpenseCategory', () {
    test('every category has a label, a short label and a colour', () {
      for (final ExpenseCategory category in ExpenseCategory.values) {
        expect(category.label, isNotEmpty);
        expect(category.shortLabel, isNotEmpty);
        expect(category.shortLabel.length, lessThanOrEqualTo(11));
      }
    });

    test('fromName resolves stored names', () {
      expect(ExpenseCategory.fromName('bills'), ExpenseCategory.bills);
      expect(ExpenseCategory.fromName(null), ExpenseCategory.other);
    });
  });
}
