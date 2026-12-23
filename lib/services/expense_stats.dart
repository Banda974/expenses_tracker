import 'package:flutter/foundation.dart';

import '../models/expense.dart';
import '../models/expense_category.dart';

/// One category's share of a month's spending.
@immutable
class CategoryTotal {
  const CategoryTotal({
    required this.category,
    required this.total,
    required this.count,
  });

  final ExpenseCategory category;
  final double total;
  final int count;

  @override
  bool operator ==(Object other) {
    return other is CategoryTotal &&
        other.category == category &&
        other.total == total &&
        other.count == count;
  }

  @override
  int get hashCode => Object.hash(category, total, count);
}

/// Everything the home screen shows for one month.
@immutable
class ExpenseSummary {
  const ExpenseSummary({
    required this.month,
    required this.total,
    required this.count,
    required this.categoryTotals,
  });

  final DateTime month;
  final double total;
  final int count;

  /// Highest spending category first.
  final List<CategoryTotal> categoryTotals;

  bool get isEmpty => count == 0;

  double get averagePerExpense => count == 0 ? 0 : total / count;

  CategoryTotal? get topCategory =>
      categoryTotals.isEmpty ? null : categoryTotals.first;
}

/// Pure functions that turn a list of expenses into the numbers the UI shows.
/// Kept separate from the store so they are easy to test.
class ExpenseStats {
  const ExpenseStats._();

  static bool isSameMonth(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month;

  /// Expenses in [month], newest first.
  static List<Expense> forMonth(Iterable<Expense> expenses, DateTime month) {
    final List<Expense> filtered = expenses
        .where((Expense expense) => isSameMonth(expense.date, month))
        .toList()
      ..sort(_newestFirst);
    return List<Expense>.unmodifiable(filtered);
  }

  static double total(Iterable<Expense> expenses) => expenses.fold<double>(
        0,
        (double sum, Expense expense) => sum + expense.amount,
      );

  /// Per-category totals for [expenses], largest first.
  static List<CategoryTotal> categoryTotals(Iterable<Expense> expenses) {
    final Map<ExpenseCategory, double> totals = <ExpenseCategory, double>{};
    final Map<ExpenseCategory, int> counts = <ExpenseCategory, int>{};
    for (final Expense expense in expenses) {
      totals.update(
        expense.category,
        (double value) => value + expense.amount,
        ifAbsent: () => expense.amount,
      );
      counts.update(
        expense.category,
        (int value) => value + 1,
        ifAbsent: () => 1,
      );
    }
    final List<CategoryTotal> result = totals.entries
        .map((MapEntry<ExpenseCategory, double> entry) => CategoryTotal(
              category: entry.key,
              total: entry.value,
              count: counts[entry.key] ?? 0,
            ))
        .toList()
      ..sort((CategoryTotal a, CategoryTotal b) {
        final int byTotal = b.total.compareTo(a.total);
        return byTotal != 0 ? byTotal : a.category.index.compareTo(b.category.index);
      });
    return List<CategoryTotal>.unmodifiable(result);
  }

  static ExpenseSummary summarise(Iterable<Expense> expenses, DateTime month) {
    final List<Expense> inMonth = forMonth(expenses, month);
    return ExpenseSummary(
      month: DateTime(month.year, month.month),
      total: total(inMonth),
      count: inMonth.length,
      categoryTotals: categoryTotals(inMonth),
    );
  }

  static int _newestFirst(Expense a, Expense b) {
    final int byDate = b.date.compareTo(a.date);
    return byDate != 0 ? byDate : a.id.compareTo(b.id);
  }
}
