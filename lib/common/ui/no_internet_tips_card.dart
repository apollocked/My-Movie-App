import 'package:flutter/material.dart';
import 'package:my_movie/core/localization/translations.dart';

class NoInternetTipsCard extends StatelessWidget {
  const NoInternetTipsCard({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tips = [
      t.connectivity.tips.airplane_mode,
      t.connectivity.tips.check_data,
      t.connectivity.tips.move_closer,
      t.connectivity.tips.restart_device,
    ];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            t.connectivity.troubleshooting_title,
            style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: theme.colorScheme.onSurface,
                ),
          ),
          const SizedBox(height: 12),
          for (final tip in tips) ...[
            if (tip != tips.first) const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.check_rounded, size: 18, color: theme.hintColor),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    tip,
                    style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.hintColor,
                        ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
