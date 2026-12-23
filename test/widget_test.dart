import 'package:expenses_tracker/main.dart';
import 'package:expenses_tracker/services/expense_repository.dart';
import 'package:expenses_tracker/services/expense_store.dart';
import 'package:expenses_tracker/utils/formatters.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<ExpenseStore> buildStore() async {
  SharedPreferences.setMockInitialValues(<String, Object>{});
  final ExpenseStore store = ExpenseStore(
    SharedPreferencesExpenseRepository(),

  );
  await store.load();
  return store;
}

void main() {
  // The tests follow the real clock so they keep passing in any month.
  final DateTime thisMonth = DateTime.now();

  testWidgets('shows an empty month with a zero total', (WidgetTester tester) async {
    final ExpenseStore store = await buildStore();
    await tester.pumpWidget(ExpensesApp(store: store));
    await tester.pumpAndSettle();

    expect(find.text(formatMonthYear(thisMonth)), findsOneWidget);
    expect(find.textContaining('0.00 EGP'), findsWidgets);
    expect(find.text('Nothing in ${formatMonthYear(thisMonth)}'), findsOneWidget);
    expect(find.text('No spending recorded this month.'), findsOneWidget);
  });

  testWidgets('adding an expense updates the total, the chart and the list',
      (WidgetTester tester) async {
    final ExpenseStore store = await buildStore();
    await tester.pumpWidget(ExpensesApp(store: store));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    await tester.enterText(find.widgetWithText(TextFormField, 'Amount'), '250');
    await tester.tap(find.text('Transport'));
    await tester.enterText(find.widgetWithText(TextFormField, 'Note (optional)'), 'Metro card');
    final Finder saveButton = find.widgetWithText(FilledButton, 'Add expense');
    await tester.ensureVisible(saveButton);
    await tester.pumpAndSettle();
    await tester.tap(saveButton);
    await tester.pumpAndSettle();

    expect(find.text('250.00 EGP'), findsWidgets);
    expect(find.text('Metro card'), findsOneWidget);
    expect(find.text('1 entry'), findsOneWidget);
    expect(find.text('Top: Transport'), findsOneWidget);
    expect(find.byType(CustomPaint), findsWidgets);
    expect(store.summary.total, 250);
  });

  testWidgets('switching to the previous month hides the expense',
      (WidgetTester tester) async {
    final ExpenseStore store = await buildStore();
    await tester.pumpWidget(ExpensesApp(store: store));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextFormField, 'Amount'), '90');
    final Finder saveButton = find.widgetWithText(FilledButton, 'Add expense');
    await tester.ensureVisible(saveButton);
    await tester.pumpAndSettle();
    await tester.tap(saveButton);
    await tester.pumpAndSettle();

    expect(find.text('90.00 EGP'), findsWidgets);

    await tester.tap(find.byTooltip('Previous month'));
    await tester.pumpAndSettle();

    final DateTime previousMonth = DateTime(thisMonth.year, thisMonth.month - 1);
    expect(find.text(formatMonthYear(previousMonth)), findsOneWidget);
    expect(find.text('Nothing in ${formatMonthYear(previousMonth)}'), findsOneWidget);
    expect(find.text('90.00 EGP'), findsNothing);
  });
}
