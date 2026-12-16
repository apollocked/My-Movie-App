import 'package:flutter/material.dart';
import 'package:my_movie/core/localization/translations.dart';

class SearchField extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  const SearchField(
      {super.key, required this.controller, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return TextField(
      controller: controller,
      style: TextStyle(
        color: theme.textTheme.bodyLarge?.color,
      ),
      onChanged: onChanged,
      decoration: InputDecoration(
        hintText: t.search.hint,
        hintStyle: theme.inputDecorationTheme.hintStyle?.copyWith(
          fontFamily: theme.textTheme.bodyLarge?.fontFamily,
        ),
        prefixIcon: Icon(Icons.search_rounded,
            color: theme.colorScheme.onSurfaceVariant, size: 22),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      ),
    );
  }
}
