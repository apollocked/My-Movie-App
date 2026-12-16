import 'package:flutter/material.dart';

class ProfileUserHeader extends StatelessWidget {
  final ThemeData theme;
  final String email;

  const ProfileUserHeader({super.key, required this.theme, required this.email});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        CircleAvatar(
          radius: 22,
          backgroundColor: theme.colorScheme.surfaceContainer,
          child: Icon(Icons.person_rounded, color: theme.colorScheme.onSurface),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(email,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyMedium?.copyWith(color: theme.hintColor)),
        ),
      ],
    );
  }
}
