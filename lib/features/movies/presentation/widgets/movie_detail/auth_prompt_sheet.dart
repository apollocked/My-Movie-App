import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:my_movie/core/localization/translations.dart';

class AuthPromptSheet extends StatelessWidget {
  final String actionMsg;

  const AuthPromptSheet({super.key, required this.actionMsg});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SafeArea(
      child: Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(t.movie_detail.prompts.login_required,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          Text('${t.movie_detail.prompts.please_sign_in.trim()} $actionMsg.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: theme.hintColor)),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () {
                Navigator.pop(context);
                context.push('/login');
              },
              child: Text(t.movie_detail.prompts.go_to_login),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(t.common.cancel),
            ),
          ),
        ],
      ),
    ));
  }

  static void show(BuildContext context, String msg) {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (ctx) => AuthPromptSheet(actionMsg: msg),
    );
  }
}
