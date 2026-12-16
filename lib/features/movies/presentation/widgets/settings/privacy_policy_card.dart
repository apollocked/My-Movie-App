import 'package:flutter/material.dart';
import 'package:my_movie/core/localization/translations.dart';

class PrivacyPolicyCard extends StatelessWidget {
  final ThemeData theme;

  const PrivacyPolicyCard({super.key, required this.theme});

  @override
  Widget build(BuildContext context) {
    return Material(
        color: theme.colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: ExpansionTile(
          shape: const Border(),
          collapsedShape: const Border(),
          leading: Icon(Icons.privacy_tip_rounded,
              color: theme.colorScheme.onSurfaceVariant, size: 22),
          title: Text(t.settings.privacy_policy,
              style: theme.textTheme.titleMedium),
          iconColor: theme.hintColor,
          collapsedIconColor: theme.hintColor,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(t.privacy.last_updated,
                      style: theme.textTheme.bodySmall?.copyWith(color: theme.hintColor)),
                  const SizedBox(height: 16),
                  _section(t.privacy.introduction, false),
                  const SizedBox(height: 20),
                  _section(t.privacy.info_collect_title, true),
                  const SizedBox(height: 8),
                  _section(t.privacy.info_collect, false),
                  const SizedBox(height: 20),
                  _section(t.privacy.how_use_title, true),
                  const SizedBox(height: 8),
                  _section(t.privacy.how_use, false),
                  const SizedBox(height: 20),
                  _section(t.privacy.data_security_title, true),
                  const SizedBox(height: 8),
                  _section(t.privacy.data_security, false),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ],
        ),
    );
  }

  Widget _section(String text, bool isTitle) {
    if (isTitle) {
      return Text(text,
          style: theme.textTheme.titleSmall?.copyWith(
              color: theme.textTheme.titleLarge?.color,
              fontWeight: FontWeight.w700));
    }
    return Text(text,
        style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.textTheme.bodyMedium?.color,
            fontWeight: FontWeight.w400,
            height: 1.6));
  }
}
