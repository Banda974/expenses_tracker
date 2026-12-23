import 'package:flutter/foundation.dart';

import '../models/expense.dart';
import 'expense_repository.dart';
import 'expense_stats.dart';

/// Holds every expense, the month currently on screen, and writes each change
/// back through the repository.
class ExpenseStore extends ChangeNotifier {
  ExpenseStore(
    this._repository, {
    DateTime? initialMonth,
    DateTime Function()? now,
  })  : _now = now ?? DateTime.now,
        _selectedMonth = monthStart(initialMonth ?? (now ?? DateTime.now)());

  final ExpenseRepository _repository;

  /// Clock seam: tests can pin "today" instead of depending on the real date.
  final DateTime Function() _now;

  List<Expense> _expenses = <Expense>[];
  DateTime _selectedMonth;
  bool _isLoading = false;

  bool get isLoading => _isLoading;

  /// First day of the month currently shown.
  DateTime get selectedMonth => _selectedMonth;

  /// Every expense, newest first.
  List<Expense> get expenses {
    final List<Expense> sorted = List<Expense>.of(_expenses)
      ..sort((Expense a, Expense b) => b.date.compareTo(a.date));
    return List<Expense>.unmodifiable(sorted);
  }

  /// Expenses in the selected month, newest first.
  List<Expense> get monthExpenses => ExpenseStats.forMonth(_expenses, _selectedMonth);

  ExpenseSummary get summary => ExpenseStats.summarise(_expenses, _selectedMonth);

  bool get canGoToNextMonth => _selectedMonth.isBefore(monthStart(_now()));

  int get totalCount => _expenses.length;

  static DateTime monthStart(DateTime date) => DateTime(date.year, date.month);

  Future<void> load() async {
    _isLoading = true;
    notifyListeners();
    _expenses = await _repository.loadExpenses();
    _isLoading = false;
    notifyListeners();
  }

  void showMonth(DateTime month) {
    final DateTime normalised = monthStart(month);
    if (normalised == _selectedMonth) {
      return;
    }
    _selectedMonth = normalised;
    notifyListeners();
  }

  void showPreviousMonth() {
    showMonth(DateTime(_selectedMonth.year, _selectedMonth.month - 1));
  }

  void showNextMonth() {
    if (!canGoToNextMonth) {
      return;
    }
    showMonth(DateTime(_selectedMonth.year, _selectedMonth.month + 1));
  }

  Future<void> addExpense(Expense expense) async {
    _expenses = <Expense>[..._expenses, expense];
    notifyListeners();
    await _persist();
  }

  Future<void> updateExpense(Expense expense) async {
    _expenses = _expenses
        .map((Expense existing) => existing.id == expense.id ? expense : existing)
        .toList();
    notifyListeners();
    await _persist();
  }

  Future<void> removeExpense(String id) async {
    _expenses = _expenses.where((Expense expense) => expense.id != id).toList();
    notifyListeners();
    await _persist();
  }

  Future<void> _persist() => _repository.saveExpenses(_expenses);
}
