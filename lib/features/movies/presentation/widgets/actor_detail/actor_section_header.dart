import 'package:flutter/material.dart';

class ActorSectionHeader extends StatelessWidget {
  final String title;
  const ActorSectionHeader({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Flexible(child: Text(title,
            style: theme.textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w800))),
      ],
    );
  }
}
