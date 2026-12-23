import 'package:expenses_tracker/models/expense.dart';
import 'package:expenses_tracker/models/expense_category.dart';
import 'package:expenses_tracker/services/expense_stats.dart';
import 'package:flutter_test/flutter_test.dart';

Expense expense(
  String id,
  double amount,
  ExpenseCategory category,
  DateTime date,
) {
  return Expense(id: id, amount: amount, category: category, date: date);
}

void main() {
  final List<Expense> sample = <Expense>[
    expense('1', 100, ExpenseCategory.food, DateTime(2026, 12, 3)),
    expense('2', 40, ExpenseCategory.transport, DateTime(2026, 12, 1)),
    expense('3', 60, ExpenseCategory.food, DateTime(2026, 12, 9)),
    expense('4', 500, ExpenseCategory.bills, DateTime(2026, 11, 15)),
  ];

  group('ExpenseStats', () {
    test('filters by month and sorts newest first', () {
      final List<Expense> december = ExpenseStats.forMonth(sample, DateTime(2026, 12));

      expect(december.map((Expense e) => e.id).toList(), <String>['3', '1', '2']);
      expect(ExpenseStats.total(december), 200);
    });

    test('summarises a month with totals and an average', () {
      final ExpenseSummary summary = ExpenseStats.summarise(sample, DateTime(2026, 12));

      expect(summary.count, 3);
      expect(summary.total, 200);
      expect(summary.averagePerExpense, closeTo(66.67, 0.01));
      expect(summary.isEmpty, isFalse);
    });

    test('groups by category, largest first, and counts entries', () {
      final ExpenseSummary summary = ExpenseStats.summarise(sample, DateTime(2026, 12));

      expect(summary.categoryTotals.first.category, ExpenseCategory.food);
      expect(summary.categoryTotals.first.total, 160);
      expect(summary.categoryTotals.first.count, 2);
      expect(summary.categoryTotals.last.category, ExpenseCategory.transport);
      expect(summary.topCategory?.category, ExpenseCategory.food);
    });

    test('returns an empty summary for a month with no expenses', () {
      final ExpenseSummary summary = ExpenseStats.summarise(sample, DateTime(2026, 10));

      expect(summary.isEmpty, isTrue);
      expect(summary.total, 0);
      expect(summary.averagePerExpense, 0);
      expect(summary.categoryTotals, isEmpty);
      expect(summary.topCategory, isNull);
    });
  });
}
