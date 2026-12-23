import 'package:material_ui/material_ui.dart';

import '../models/expense.dart';
import '../services/expense_csv_exporter.dart';
import '../services/expense_stats.dart';
import '../services/expense_store.dart';
import '../utils/formatters.dart';
import '../widgets/app_card.dart';
import '../widgets/category_chart.dart';
import '../widgets/empty_state.dart';
import '../widgets/expense_tile.dart';
import '../widgets/month_selector.dart';
import '../widgets/summary_card.dart';
import 'expense_form_screen.dart';

/// Monthly overview: total, category chart, and the expenses of the selected
/// month.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.store});

  final ExpenseStore store;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Expenses'),
        actions: <Widget>[
          IconButton(
            onPressed: () => _exportCsv(context),
            tooltip: 'Export CSV',
            icon: const Icon(Icons.ios_share_outlined),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(context),
        icon: const Icon(Icons.add),
        label: const Text('Add expense'),
      ),
      body: ListenableBuilder(
        listenable: store,
        builder: (BuildContext context, Widget? _) {
          if (store.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          final ExpenseSummary summary = store.summary;
          final List<Expense> expenses = store.monthExpenses;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
            children: <Widget>[
              MonthSelector(
                month: store.selectedMonth,
                onPrevious: store.showPreviousMonth,
                onNext: store.showNextMonth,
                canGoNext: store.canGoToNextMonth,
              ),
              const SizedBox(height: 4),
              SummaryCard(summary: summary),
              const SizedBox(height: 12),
              _CategoryBreakdown(summary: summary),
              const SizedBox(height: 20),
              Row(
                children: <Widget>[
                  Text(
                    'Expenses',
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  const Spacer(),
                  Text(
                    expenses.length == 1 ? '1 entry' : '${expenses.length} entries',
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (expenses.isEmpty)
                SizedBox(
                  height: 220,
                  child: EmptyState(
                    icon: Icons.receipt_long_outlined,
                    title: 'Nothing in ${formatMonthYear(store.selectedMonth)}',
                    message: 'Tap "Add expense" to log what you spend. '
                        'Totals and the category chart update as you go.',
                  ),
                )
              else
                ...expenses.map(
                  (Expense expense) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Dismissible(
                      key: ValueKey<String>(expense.id),
                      direction: DismissDirection.endToStart,
                      confirmDismiss: (DismissDirection _) =>
                          _confirmDelete(context, expense),
                      onDismissed: (DismissDirection _) =>
                          store.removeExpense(expense.id),
                      background: _deleteBackground(context),
                      child: ExpenseTile(
                        expense: expense,
                        onTap: () => _openForm(context, expense: expense),
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _deleteBackground(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Container(
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: scheme.errorContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Icon(Icons.delete_outline, color: scheme.onErrorContainer),
    );
  }

  Future<void> _openForm(BuildContext context, {Expense? expense}) async {
    final bool? saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (BuildContext context) =>
            ExpenseFormScreen(store: store, expense: expense),
      ),
    );
    if (saved == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(expense == null ? 'Expense added' : 'Expense updated')),
      );
    }
  }

  Future<bool> _confirmDelete(BuildContext context, Expense expense) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Delete expense?'),
          content: Text(
            '${formatMoney(expense.amount)} on ${formatShortDate(expense.date)} '
            'will be removed.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
    return confirmed ?? false;
  }

  Future<void> _exportCsv(BuildContext context) async {
    final List<Expense> expenses = store.monthExpenses;
    if (expenses.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'No expenses in ${formatMonthYear(store.selectedMonth)} to export.',
          ),
        ),
      );
      return;
    }
    final String csv = ExpenseCsvExporter.toCsv(expenses);
    await ExpenseCsvExporter.copyToClipboard(csv);
    if (!context.mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${expenses.length} rows copied to the clipboard as CSV'),
        action: SnackBarAction(
          label: 'View',
          onPressed: () => _showCsvDialog(context, csv),
        ),
      ),
    );
  }

  void _showCsvDialog(BuildContext context, String csv) {
    showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        final ThemeData theme = Theme.of(dialogContext);
        return AlertDialog(
          title: const Text('CSV export'),
          content: SizedBox(
            width: double.maxFinite,
            child: SingleChildScrollView(
              child: SelectableText(
                csv,
                style: theme.textTheme.bodySmall?.copyWith(height: 1.4),
              ),
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Close'),
            ),
            FilledButton(
              onPressed: () async {
                await ExpenseCsvExporter.copyToClipboard(csv);
                if (dialogContext.mounted) {
                  Navigator.of(dialogContext).pop();
                }
              },
              child: const Text('Copy again'),
            ),
          ],
        );
      },
    );
  }
}

/// Chart card: per-category totals for the selected month.
class _CategoryBreakdown extends StatelessWidget {
  const _CategoryBreakdown({required this.summary});

  final ExpenseSummary summary;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final CategoryTotal? top = summary.topCategory;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Text(
                'By category',
                style: theme.textTheme.titleSmall
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
              const Spacer(),
              if (top != null)
                Text(
                  'Top: ${top.category.shortLabel}',
                  style: theme.textTheme.labelSmall
                      ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
            ],
          ),
          const SizedBox(height: 12),
          if (summary.isEmpty)
            Text(
              'No spending recorded this month.',
              style: theme.textTheme.bodySmall
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            )
          else
            CategoryChart(totals: summary.categoryTotals),
        ],
      ),
    );
  }
}
