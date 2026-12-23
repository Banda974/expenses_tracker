import 'package:flutter/services.dart';

import '../models/expense.dart';
import '../utils/formatters.dart';

/// Turns a list of expenses into CSV and puts it on the clipboard.
///
/// Clipboard export keeps the app dependency-free: no file picker and no
/// storage plugin, and it behaves the same on Android and iOS.
class ExpenseCsvExporter {
  const ExpenseCsvExporter._();

  static const List<String> header = <String>[
    'date',
    'category',
    'amount',
    'note',
  ];

  static String toCsv(List<Expense> expenses) {
    final StringBuffer buffer = StringBuffer()..writeln(header.join(','));
    for (final Expense expense in expenses) {
      buffer.writeln(<String>[
        formatIsoDate(expense.date),
        escapeField(expense.category.label),
        expense.amount.toStringAsFixed(2),
        escapeField(expense.note),
      ].join(','));
    }
    return buffer.toString();
  }

  static Future<void> copyToClipboard(String csv) {
    return Clipboard.setData(ClipboardData(text: csv));
  }

  /// RFC 4180 style escaping: wrap in quotes and double any inner quote when
  /// the value contains a comma, a quote or a line break.
  static String escapeField(String value) {
    final bool needsQuotes = value.contains(',') ||
        value.contains('"') ||
        value.contains('\n') ||
        value.contains('\r');
    if (!needsQuotes) {
      return value;
    }
    return '"${value.replaceAll('"', '""')}"';
  }
}
