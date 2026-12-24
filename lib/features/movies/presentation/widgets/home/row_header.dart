import 'package:flutter/material.dart';
import 'package:my_movie/core/localization/translations.dart';

class RowHeader extends StatelessWidget {
  final String title;
  final VoidCallback? onSeeAll;

  const RowHeader({super.key, required this.title, this.onSeeAll});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(20, 4, 8, 4),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Row(
          children: [
            Expanded(
              child: Text(title,
                  // "Because you saved" ends with the film's name.
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.w800)),
            ),
            if (onSeeAll != null)
              TextButton.icon(
                onPressed: onSeeAll,
                style: TextButton.styleFrom(foregroundColor: theme.hintColor),
                iconAlignment: IconAlignment.end,
                icon: const Icon(Icons.chevron_right_rounded, size: 20),
                label: Text(t.common.see_all),
              ),
          ],
        ),
      ),
    );
  }
}
