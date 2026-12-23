// Renders the app with sample data and writes PNGs to docs/screenshots/.
// Not part of `flutter test` (which only runs test/); run it directly:
//   flutter test tool/screenshot_test.dart
import 'dart:io';
import 'dart:ui' as ui;

import 'package:expenses_tracker/main.dart';
import 'package:expenses_tracker/models/expense.dart';
import 'package:expenses_tracker/models/expense_category.dart';
import 'package:expenses_tracker/services/expense_store.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../test/support/fake_expense_repository.dart';

const String _fontDir = '/tmp/flutter/bin/cache/artifacts/material_fonts';

Future<void> loadFont(String family, List<String> files) async {
  final FontLoader loader = FontLoader(family);
  for (final String file in files) {
    final File font = File('$_fontDir/$file');
    if (!font.existsSync()) {
      continue;
    }
    final Uint8List bytes = font.readAsBytesSync();
    loader.addFont(Future<ByteData>.value(ByteData.sublistView(bytes)));
  }
  await loader.load();
}

Future<void> capture(WidgetTester tester, GlobalKey key, String name) async {
  final RenderRepaintBoundary boundary =
      tester.renderObject(find.byKey(key)) as RenderRepaintBoundary;
  await tester.runAsync(() async {
    final ui.Image image = await boundary.toImage(pixelRatio: 2);
    final ByteData? data = await image.toByteData(format: ui.ImageByteFormat.png);
    final Directory dir = Directory('docs/screenshots');
    dir.createSync(recursive: true);
    File('${dir.path}/$name.png').writeAsBytesSync(data!.buffer.asUint8List());
  });
}

void main() {
  testWidgets('capture expense screenshots', (WidgetTester tester) async {
    await loadFont('Roboto', <String>[
      'Roboto-Regular.ttf',
      'Roboto-Medium.ttf',
      'Roboto-Bold.ttf',
    ]);
    await loadFont('MaterialIcons', <String>['MaterialIcons-Regular.otf']);

    debugDisableShadows = false;
    addTearDown(() => debugDisableShadows = true);
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final DateTime today = Expense.dateOnly(DateTime.now());
    final ExpenseStore store = ExpenseStore(FakeExpenseRepository());
    await store.load();
    for (final Expense expense in <Expense>[
      Expense(id: '1', amount: 45.5, category: ExpenseCategory.food, date: today, note: 'Weekly groceries'),
      Expense(id: '2', amount: 120, category: ExpenseCategory.transport, date: today.subtract(const Duration(days: 1)), note: 'Metro card top-up'),
      Expense(id: '3', amount: 250, category: ExpenseCategory.bills, date: today.subtract(const Duration(days: 2)), note: 'Electricity bill'),
      Expense(id: '4', amount: 60, category: ExpenseCategory.food, date: today.subtract(const Duration(days: 3)), note: 'Coffee with friends'),
      Expense(id: '5', amount: 35, category: ExpenseCategory.entertainment, date: today.subtract(const Duration(days: 4)), note: 'Cinema ticket'),
    ]) {
      await store.addExpense(expense);
    }

    final GlobalKey key = GlobalKey();
    await tester.pumpWidget(RepaintBoundary(key: key, child: ExpensesApp(store: store)));
    await tester.pumpAndSettle();
    await capture(tester, key, 'expenses-home');

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await capture(tester, key, 'expenses-add');
  });
}
