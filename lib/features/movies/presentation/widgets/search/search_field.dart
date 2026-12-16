import 'package:flutter/material.dart';
import 'package:my_movie/core/localization/translations.dart';

class SearchField extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final ValueChanged<String>? onSubmitted;

  const SearchField(
      {super.key,
      required this.controller,
      required this.onChanged,
      this.onSubmitted});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return TextField(
      controller: controller,
      style: theme.textTheme.bodyLarge,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: t.search.hint,
        prefixIcon: Icon(Icons.search_rounded,
            color: theme.colorScheme.onSurfaceVariant, size: 22),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      ),
    );
  }
}
