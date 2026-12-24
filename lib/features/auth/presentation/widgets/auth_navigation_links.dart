// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_movie/core/localization/translations.dart';
import '../blocs/auth_bloc.dart';
import '../blocs/auth_event.dart';

class AuthNavigationLinks extends StatelessWidget {
  final String primaryText;
  final String linkText;
  final String linkRoute;
  final bool showBackButton;

  const AuthNavigationLinks({
    super.key,
    required this.primaryText,
    required this.linkText,
    required this.linkRoute,
    this.showBackButton = true,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      children: [
        const SizedBox(height: 16),
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(primaryText,
                style: theme.textTheme.bodyMedium
                    ?.copyWith(color: theme.hintColor)),
            TextButton(
              onPressed: () => context.pushReplacement(linkRoute),
              child: Text(linkText),
            ),
          ],
        ),
        if (showBackButton) ...[
          const SizedBox(height: 16),
          TextButton.icon(
            onPressed: () {
              context.read<AuthBloc>().add(const ContinueAsGuestRequested());
              Future.microtask(() => context.go('/'));
            },
            icon: const Icon(Icons.arrow_back_rounded),
            label: Text(t.common.back_to_browse),
          ),
        ],
      ],
    );
  }
}
