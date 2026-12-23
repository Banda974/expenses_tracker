import 'package:material_ui/material_ui.dart';

import '../services/expense_stats.dart';
import '../utils/formatters.dart';
import 'app_card.dart';

/// The headline number for the selected month: total spent, how many
/// expenses that is, and the average per expense.
class SummaryCard extends StatelessWidget {
  const SummaryCard({super.key, required this.summary});

  final ExpenseSummary summary;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return AppCard(
      color: scheme.primaryContainer,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'Total spent',
            style: theme.textTheme.labelMedium
                ?.copyWith(color: scheme.onPrimaryContainer.withValues(alpha: 0.8)),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              formatMoney(summary.total),
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: scheme.onPrimaryContainer,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              _MiniStat(
                label: summary.count == 1 ? '1 expense' : '${summary.count} expenses',
                icon: Icons.receipt_outlined,
              ),
              const SizedBox(width: 16),
              _MiniStat(
                label: 'avg ${formatMoney(summary.averagePerExpense)}',
                icon: Icons.show_chart,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({required this.label, required this.icon});

  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Color color =
        theme.colorScheme.onPrimaryContainer.withValues(alpha: 0.85);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 6),
        Text(label, style: theme.textTheme.bodySmall?.copyWith(color: color)),
      ],
    );
  }
}
