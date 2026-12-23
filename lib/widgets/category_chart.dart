import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../services/expense_stats.dart';
import '../utils/formatters.dart';

/// Horizontal bar chart of spending per category.
///
/// Drawn with a [CustomPainter] on purpose: no chart package, full control of
/// label placement, and the bars are just rounded rects scaled to the largest
/// category.
class CategoryChart extends StatelessWidget {
  const CategoryChart({super.key, required this.totals});

  static const double rowHeight = 34;

  final List<CategoryTotal> totals;

  @override
  Widget build(BuildContext context) {
    if (totals.isEmpty) {
      return const SizedBox.shrink();
    }
    final ThemeData theme = Theme.of(context);
    final double maxTotal = totals
        .map((CategoryTotal total) => total.total)
        .reduce((double a, double b) => math.max(a, b));

    return SizedBox(
      height: totals.length * rowHeight,
      width: double.infinity,
      child: CustomPaint(
        painter: _CategoryBarPainter(
          totals: totals,
          maxTotal: maxTotal,
          rowHeight: rowHeight,
          labelStyle: (theme.textTheme.bodySmall ?? const TextStyle(fontSize: 12))
              .copyWith(color: theme.colorScheme.onSurface),
          valueStyle: (theme.textTheme.labelSmall ?? const TextStyle(fontSize: 11))
              .copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w600,
          ),
          trackColor: theme.colorScheme.surfaceContainerHighest,
        ),
      ),
    );
  }
}

class _CategoryBarPainter extends CustomPainter {
  _CategoryBarPainter({
    required this.totals,
    required this.maxTotal,
    required this.rowHeight,
    required this.labelStyle,
    required this.valueStyle,
    required this.trackColor,
  });

  final List<CategoryTotal> totals;
  final double maxTotal;
  final double rowHeight;
  final TextStyle labelStyle;
  final TextStyle valueStyle;
  final Color trackColor;

  static const double _labelWidth = 78;
  static const double _valueWidth = 96;
  static const double _gap = 8;
  static const double _barHeight = 10;

  @override
  void paint(Canvas canvas, Size size) {
    final double barLeft = _labelWidth + _gap;
    final double barMaxWidth =
        math.max(0, size.width - barLeft - _valueWidth - _gap);
    final Paint trackPaint = Paint()..color = trackColor;
    final Paint barPaint = Paint();

    for (int i = 0; i < totals.length; i++) {
      final CategoryTotal entry = totals[i];
      final double rowTop = i * rowHeight;
      final double barTop = rowTop + (rowHeight - _barHeight) / 2;

      final TextPainter label = TextPainter(
        text: TextSpan(text: entry.category.shortLabel, style: labelStyle),
        textDirection: TextDirection.ltr,
        maxLines: 1,
        ellipsis: '…',
      )..layout(maxWidth: _labelWidth);
      label.paint(canvas, Offset(0, rowTop + (rowHeight - label.height) / 2));

      final RRect track = RRect.fromRectAndRadius(
        Rect.fromLTWH(barLeft, barTop, barMaxWidth, _barHeight),
        const Radius.circular(5),
      );
      canvas.drawRRect(track, trackPaint);

      final double fraction =
          maxTotal <= 0 ? 0 : (entry.total / maxTotal).clamp(0.0, 1.0);
      final double barWidth = barMaxWidth * fraction;
      if (barWidth > 0) {
        barPaint.color = entry.category.color;
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(barLeft, barTop, barWidth, _barHeight),
            const Radius.circular(5),
          ),
          barPaint,
        );
      }

      final TextPainter value = TextPainter(
        text: TextSpan(text: formatMoney(entry.total), style: valueStyle),
        textDirection: TextDirection.ltr,
        maxLines: 1,
        ellipsis: '…',
      )..layout(maxWidth: _valueWidth);
      value.paint(
        canvas,
        Offset(size.width - value.width, rowTop + (rowHeight - value.height) / 2),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _CategoryBarPainter oldDelegate) {
    return oldDelegate.totals != totals ||
        oldDelegate.maxTotal != maxTotal ||
        oldDelegate.rowHeight != rowHeight ||
        oldDelegate.labelStyle != labelStyle ||
        oldDelegate.valueStyle != valueStyle ||
        oldDelegate.trackColor != trackColor;
  }
}
