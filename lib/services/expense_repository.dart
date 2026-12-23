import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/expense.dart';

/// Storage boundary for the expenses.
abstract class ExpenseRepository {
  Future<List<Expense>> loadExpenses();

  Future<void> saveExpenses(List<Expense> expenses);
}

/// Stores the expenses as a JSON list in [SharedPreferences].
class SharedPreferencesExpenseRepository implements ExpenseRepository {
  SharedPreferencesExpenseRepository({this.storageKey = _defaultKey});

  static const String _defaultKey = 'expenses_v1';

  final String storageKey;

  @override
  Future<List<Expense>> loadExpenses() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? raw = prefs.getString(storageKey);
    if (raw == null || raw.isEmpty) {
      return <Expense>[];
    }
    return decodeExpenses(raw);
  }

  @override
  Future<void> saveExpenses(List<Expense> expenses) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(storageKey, encodeExpenses(expenses));
  }

  /// Decodes a stored payload, skipping entries that cannot be read rather
  /// than losing the whole history.
  static List<Expense> decodeExpenses(String raw) {
    final Object? decoded;
    try {
      decoded = jsonDecode(raw);
    } on FormatException {
      return <Expense>[];
    }
    if (decoded is! List) {
      return <Expense>[];
    }
    final List<Expense> expenses = <Expense>[];
    for (final Object? entry in decoded) {
      if (entry is Map) {
        try {
          expenses.add(Expense.fromJson(entry.cast<String, Object?>()));
        } on TypeError {
          continue;
        } on FormatException {
          continue;
        }
      }
    }
    return expenses;
  }

  static String encodeExpenses(List<Expense> expenses) {
    return jsonEncode(expenses.map((Expense expense) => expense.toJson()).toList());
  }
}
