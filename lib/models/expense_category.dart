import 'package:material_ui/material_ui.dart';

/// The fixed set of categories an expense can belong to.
///
/// Colour and icon live with the category so the chart, the list and the form
/// always agree on how a category looks.
enum ExpenseCategory {
  food('Food & Groceries', 'Food', Icons.restaurant_outlined, Color(0xFFEF6C00)),
  transport('Transport', 'Transport', Icons.directions_bus_outlined, Color(0xFF1565C0)),
  bills('Bills & Utilities', 'Bills', Icons.receipt_long_outlined, Color(0xFF6A1B9A)),
  shopping('Shopping', 'Shopping', Icons.shopping_bag_outlined, Color(0xFFC62828)),
  health('Health', 'Health', Icons.medical_services_outlined, Color(0xFF00897B)),
  entertainment('Entertainment', 'Leisure', Icons.movie_outlined, Color(0xFF4527A0)),
  education('Education', 'Education', Icons.school_outlined, Color(0xFF2E7D32)),
  other('Other', 'Other', Icons.category_outlined, Color(0xFF546E7A));

  const ExpenseCategory(this.label, this.shortLabel, this.icon, this.color);

  /// Full label used in the list and the form.
  final String label;

  /// Compact label used in the chart, where space is tight.
  final String shortLabel;

  final IconData icon;
  final Color color;

  /// Resolves a stored category name, falling back to [other] so a renamed or
  /// unknown value never breaks loading.
  static ExpenseCategory fromName(String? name) {
    for (final ExpenseCategory category in values) {
      if (category.name == name) {
        return category;
      }
    }
    return ExpenseCategory.other;
  }
}
