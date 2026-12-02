import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatting.dart';

class ChangeBadge extends StatelessWidget {
  final double change;
  final double changePercent;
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
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 16),
          Text(
            formatPercent(changePercent.abs()),
            style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w500),
          ),
        ],
      );
    }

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
              style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w500),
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
