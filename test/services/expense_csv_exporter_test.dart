import 'package:expenses_tracker/models/expense.dart';
import 'package:expenses_tracker/models/expense_category.dart';
import 'package:expenses_tracker/services/expense_csv_exporter.dart';
import 'package:expenses_tracker/services/expense_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:expenses_tracker/services/expense_repository.dart';

import '../support/fake_expense_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ExpenseCsvExporter', () {
    test('writes a header and one row per expense', () {
      final String csv = ExpenseCsvExporter.toCsv(<Expense>[
        Expense(
          id: '1',
          amount: 42.5,
          category: ExpenseCategory.food,
          date: DateTime(2026, 12, 23),
          note: 'Lunch',
        ),
        Expense(
          id: '2',
          amount: 10,
          category: ExpenseCategory.other,
          date: DateTime(2026, 12, 24),
        ),
      ]);
      final List<String> lines = csv.trim().split('\n');

      expect(lines.first, 'date,category,amount,note');
      expect(lines[1], '2026-12-23,Food & Groceries,42.50,Lunch');
      expect(lines[2], '2026-12-24,Other,10.00,');
      expect(lines.length, 3);
    });

    test('escapes commas and quotes in notes', () {
      expect(ExpenseCsvExporter.escapeField('coffee, croissant'), '"coffee, croissant"');
      expect(ExpenseCsvExporter.escapeField('12" pizza'), '"12"" pizza"');
      expect(ExpenseCsvExporter.escapeField('plain'), 'plain');
    });
  });

  group('ExpenseStore', () {
    test('month navigation stops at the current month', () async {
      final ExpenseStore store = ExpenseStore(
        FakeExpenseRepository(),
        initialMonth: DateTime(2026, 12),
        now: () => DateTime(2026, 12, 23),
      );
      await store.load();

      store.showPreviousMonth();
      expect(store.selectedMonth, DateTime(2026, 11));

      store.showNextMonth();
      expect(store.selectedMonth, DateTime(2026, 12));
      expect(store.canGoToNextMonth, isFalse);
    });

    test('add, update and delete are persisted', () async {
      final FakeExpenseRepository repository = FakeExpenseRepository();
      final ExpenseStore store = ExpenseStore(repository, initialMonth: DateTime(2026, 12));
      await store.load();

      final Expense lunch = Expense.create(
        amount: 55,
        category: ExpenseCategory.food,
        date: DateTime(2026, 12, 20),
        note: 'Lunch',
      );
      await store.addExpense(lunch);
      expect(repository.saveCount, 1);
      expect(store.summary.total, 55);

      await store.updateExpense(lunch.copyWith(amount: 60));
      expect(repository.saveCount, 2);
      expect(store.summary.total, 60);

      await store.removeExpense(lunch.id);
      expect(repository.saveCount, 3);
      expect(store.summary.isEmpty, isTrue);
    });

    test('saves and reloads through shared_preferences', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final SharedPreferencesExpenseRepository repository =
          SharedPreferencesExpenseRepository();

      await repository.saveExpenses(<Expense>[
        Expense(
          id: '1',
          amount: 42.5,
          category: ExpenseCategory.food,
          date: DateTime(2026, 12, 23),
          note: 'Lunch',
        ),
      ]);
      final List<Expense> loaded = await repository.loadExpenses();

      expect(loaded.length, 1);
      expect(loaded.single.amount, 42.5);
      expect(loaded.single.category, ExpenseCategory.food);
      expect(SharedPreferencesExpenseRepository.decodeExpenses('not json'), isEmpty);
    });
  });
}
