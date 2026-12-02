import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';

/// Centred placeholder shown when a list or screen has no content.
///
/// Renders a large icon, a title, a subtitle, and an optional call-to-action
/// widget (e.g. a button to create the first item).
class EmptyState extends StatelessWidget {
  /// Icon shown at the top of the placeholder.
  final IconData icon;

  /// Short headline explaining why the screen is empty.
  final String title;

  /// Supporting text with a hint about what the user can do.
  final String subtitle;

  /// Optional action widget displayed below the subtitle.
  final Widget? action;

  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 64, color: AppColors.textTertiary),
            const SizedBox(height: 16),
            Text(
              title,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
              ),
              textAlign: TextAlign.center,
            ),
            if (action != null) ...[
              const SizedBox(height: 24),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}
