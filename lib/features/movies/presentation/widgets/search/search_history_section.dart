import 'package:flutter/material.dart';
import 'package:my_movie/core/localization/translations.dart';

class SearchHistorySection extends StatelessWidget {
  final List<String> history;
  final VoidCallback onClear;
  final ValueChanged<String> onRemove;
  final ValueChanged<String> onTap;

  const SearchHistorySection({
    super.key,
    required this.history,
    required this.onClear,
    required this.onRemove,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(20, 4, 8, 4),
          child: Row(
            children: [
              Expanded(
                child: Text(t.search.recent_searches,
                    style: theme.textTheme.titleLarge
                        ?.copyWith(fontWeight: FontWeight.w800)),
              ),
              TextButton(
                onPressed: onClear,
                style: TextButton.styleFrom(foregroundColor: theme.hintColor),
                child: Text(t.search.clear),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            children: history.take(5).map((query) {
              return ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.history_rounded, color: muted, size: 20),
                title: Text(query,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium
                        ?.copyWith(color: theme.colorScheme.onSurface)),
                trailing: IconButton(
                  tooltip: MaterialLocalizations.of(context).deleteButtonTooltip,
                  icon: const Icon(Icons.close_rounded, size: 18),
                  color: muted,
                  onPressed: () => onRemove(query),
                ),
                onTap: () => onTap(query),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}
