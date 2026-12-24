import 'package:flutter/material.dart';
import 'package:my_movie/core/localization/translations.dart';
import 'package:my_movie/core/utils/locale_utils.dart';

class ActorBiographyCard extends StatefulWidget {
  final String biography;
  const ActorBiographyCard({super.key, required this.biography});

  @override
  State<ActorBiographyCard> createState() => _ActorBiographyCardState();
}

class _ActorBiographyCardState extends State<ActorBiographyCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // shortcut: length guess instead of measuring lines, measure with TextPainter if short bios show a needless toggle.
    final long = widget.biography.length > 280;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.biography,
            textDirection: directionOf(widget.biography),
            maxLines: long && !_expanded ? 5 : null,
            overflow: long && !_expanded ? TextOverflow.ellipsis : null,
            style: theme.textTheme.bodyMedium?.copyWith(
                height: 1.7, color: theme.colorScheme.onSurfaceVariant)),
        if (long)
          TextButton(
            onPressed: () => setState(() => _expanded = !_expanded),
            style: TextButton.styleFrom(
                foregroundColor: theme.hintColor,
                padding: EdgeInsets.zero,
                alignment: AlignmentDirectional.centerStart),
            child: Text(_expanded ? t.common.less : t.common.more),
          ),
      ],
    );
  }
}
