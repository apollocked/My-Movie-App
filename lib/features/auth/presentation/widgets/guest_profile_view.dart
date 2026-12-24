import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:my_movie/common/widgets/animated_button.dart';
import 'package:my_movie/core/localization/translations.dart';

class GuestProfileView extends StatelessWidget {
  const GuestProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bottom = MediaQuery.of(context).padding.bottom;

    return Padding(
      padding: EdgeInsets.only(left: 20, right: 20, bottom: bottom + 120),
      child: Column(
        children: [
          const SizedBox(height: 24),
          _buildHeader(theme),
          const SizedBox(height: 24),
          _buildAuthButtons(context, theme),
        ],
      ),
    );
  }

  Widget _buildHeader(ThemeData theme) {
    return Column(
      children: [
        Icon(Icons.account_circle_outlined,
            size: 48, color: theme.colorScheme.onSurfaceVariant),
        const SizedBox(height: 16),
        Text(
          t.auth.join_community,
          textAlign: TextAlign.center,
          style: theme.textTheme.headlineSmall
              ?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 12),
        Text(
          t.auth.join_subtitle,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium
              ?.copyWith(color: theme.hintColor, height: 1.5),
        ),
      ],
    );
  }

  Widget _buildAuthButtons(BuildContext context, ThemeData theme) {
    return Column(
      children: [
        AnimatedButton(
          text: t.auth.login,
          onPressed: () => context.push('/login'),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton(
            onPressed: () => context.push('/signup'),
            child: Text(t.auth.create_account),
          ),
        ),
      ],
    );
  }
}
