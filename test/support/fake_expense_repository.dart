import 'package:expenses_tracker/models/expense.dart';
import 'package:expenses_tracker/services/expense_repository.dart';

/// In-memory repository used by the tests. [saveCount] and [lastSaved] let a
/// test assert that a change was actually persisted.
class FakeExpenseRepository implements ExpenseRepository {
  FakeExpenseRepository([List<Expense>? initial])
      : _expenses = List<Expense>.of(initial ?? <Expense>[]);

  List<Expense> _expenses;
  int saveCount = 0;

  List<Expense> get lastSaved => List<Expense>.unmodifiable(_expenses);

  @override
  Future<List<Expense>> loadExpenses() async => List<Expense>.of(_expenses);

  @override
  Future<void> saveExpenses(List<Expense> expenses) async {
    _expenses = List<Expense>.of(expenses);
    saveCount++;
  }
}
