import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../models/expense.dart';
import '../models/expense_category.dart';
import '../services/expense_store.dart';
import '../utils/formatters.dart';

/// Add or edit a single expense.
class ExpenseFormScreen extends StatefulWidget {
  const ExpenseFormScreen({super.key, required this.store, this.expense});

  final ExpenseStore store;

  /// Null when adding a new expense.
  final Expense? expense;

  @override
  State<ExpenseFormScreen> createState() => _ExpenseFormScreenState();
}

class _ExpenseFormScreenState extends State<ExpenseFormScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  late final TextEditingController _amountController;
  late final TextEditingController _noteController;
  late ExpenseCategory _category;
  late DateTime _date;

  bool get _isEditing => widget.expense != null;

  @override
  void initState() {
    super.initState();
    final Expense? expense = widget.expense;
    _amountController = TextEditingController(
      text: expense == null ? '' : expense.amount.toStringAsFixed(2),
    );
    _noteController = TextEditingController(text: expense?.note ?? '');
    _category = expense?.category ?? ExpenseCategory.food;
    _date = expense?.date ?? Expense.dateOnly(DateTime.now());
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final DateTime today = Expense.dateOnly(DateTime.now());
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _date.isAfter(today) ? today : _date,
      firstDate: DateTime(today.year - 5),
      lastDate: today,
      helpText: 'Expense date',
    );
    if (picked != null && mounted) {
      setState(() => _date = Expense.dateOnly(picked));
    }
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    final double amount = double.parse(_amountController.text.trim());
    final String note = _noteController.text.trim();

    final Expense? existing = widget.expense;
    if (existing == null) {
      await widget.store.addExpense(
        Expense.create(amount: amount, category: _category, date: _date, note: note),
      );
    } else {
      await widget.store.updateExpense(
        existing.copyWith(amount: amount, category: _category, date: _date, note: note),
      );
    }
    if (!mounted) {
      return;
    }
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Edit expense' : 'New expense')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
          children: <Widget>[
            TextFormField(
              controller: _amountController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              textInputAction: TextInputAction.next,
              inputFormatters: <TextInputFormatter>[
                FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
              ],
              decoration: InputDecoration(
                labelText: 'Amount',
                prefixIcon: const Icon(Icons.payments_outlined),
                suffixText: kCurrencyCode,
                border: const OutlineInputBorder(),
              ),
              validator: (String? value) {
                final String text = value?.trim() ?? '';
                if (text.isEmpty) {
                  return 'Enter an amount';
                }
                final double? parsed = double.tryParse(text);
                if (parsed == null || parsed <= 0) {
                  return 'Enter an amount above 0';
                }
                return null;
              },
            ),
            const SizedBox(height: 20),
            Text('Category', style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: ExpenseCategory.values.map((ExpenseCategory category) {
                final bool selected = category == _category;
                return ChoiceChip(
                  selected: selected,
                  onSelected: (_) => setState(() => _category = category),
                  avatar: Icon(
                    category.icon,
                    size: 18,
                    color: selected ? category.color : theme.colorScheme.onSurfaceVariant,
                  ),
                  label: Text(category.label),
                  labelStyle: theme.textTheme.bodyMedium?.copyWith(
                    color: selected ? category.color : theme.colorScheme.onSurface,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                  ),
                  selectedColor: category.color.withValues(alpha: 0.14),
                  showCheckmark: false,
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
            Text('Date', style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: _pickDate,
              icon: const Icon(Icons.calendar_today_outlined, size: 18),
              label: Text(formatShortDate(_date)),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
                alignment: Alignment.centerLeft,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _noteController,
              textCapitalization: TextCapitalization.sentences,
              maxLines: 3,
              maxLength: 120,
              decoration: const InputDecoration(
                labelText: 'Note (optional)',
                hintText: 'What was it for?',
                border: OutlineInputBorder(),
                alignLabelWithHint: true,
              ),
              onFieldSubmitted: (_) => _submit(),
            ),
            const SizedBox(height: 8),
            FilledButton.icon(
              onPressed: _submit,
              icon: const Icon(Icons.check),
              label: Text(_isEditing ? 'Save changes' : 'Add expense'),
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
            ),
          ],
        ),
      ),
    );
  }
}
