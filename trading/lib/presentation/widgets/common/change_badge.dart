import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatting.dart';

/// Displays an intraday price change as a coloured badge.
///
/// In [compact] mode shows only the percentage with a small arrow icon.
/// In full mode shows both the absolute change and percentage stacked vertically.
class ChangeBadge extends StatelessWidget {
  /// Absolute price change (positive = gain, negative = loss).
  final double change;

  /// Percentage change, used in both modes.
  final double changePercent;

  /// When true, renders a single-line percentage-only badge.
  final bool compact;

  const ChangeBadge({
    super.key,
    required this.change,
    required this.changePercent,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final isPositive = change >= 0;
    final color = isPositive ? AppColors.gain : AppColors.loss;
    final icon = isPositive ? Icons.arrow_drop_up : Icons.arrow_drop_down;

    if (compact) {
      // Single-line badge: arrow + percentage only.
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 16),
          Text(
            formatPercent(changePercent.abs()),
            style: TextStyle(
                color: color, fontSize: 12, fontWeight: FontWeight.w500),
          ),
        ],
      );
    }

    // Full badge: absolute change on top, percentage below.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 16),
            Text(
              formatChange(change),
              style: TextStyle(
                  color: color, fontSize: 12, fontWeight: FontWeight.w500),
            ),
          ],
        ),
        Text(
          '(${formatPercent(changePercent)})',
          style: TextStyle(color: color, fontSize: 11),
        ),
      ],
    );
  }
}
