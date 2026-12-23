import 'package:material_ui/material_ui.dart';

import 'screens/home_screen.dart';
import 'services/expense_repository.dart';
import 'services/expense_store.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final ExpenseStore store = ExpenseStore(
    SharedPreferencesExpenseRepository(),
  );
  await store.load();
  runApp(ExpensesApp(store: store));
}

/// Root widget. The store is created once and passed down explicitly, so no
/// state-management package is needed.
class ExpensesApp extends StatelessWidget {
  const ExpensesApp({super.key, required this.store});

  final ExpenseStore store;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Expenses',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: HomeScreen(store: store),
    );
  }
}
