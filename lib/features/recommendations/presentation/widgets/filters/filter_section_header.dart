import 'package:flutter/material.dart';

class FilterSectionHeader extends StatelessWidget {
  final IconData icon;
  final String text;
  final String? trailing;

  const FilterSectionHeader({
    super.key,
    required this.icon,
    required this.text,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              text,
              style: theme.textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
          ),
          if (trailing != null)
            Text(
              trailing!,
              style: theme.textTheme.labelMedium
                  ?.copyWith(color: theme.hintColor),
            ),
        ],
      ),
    );
  }
}
