import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_movie/core/localization/translations.dart';
import 'package:my_movie/features/movies/presentation/blocs/settings_cubit/settings_cubit.dart';
import 'package:my_movie/features/movies/presentation/widgets/settings/privacy_policy_card.dart';
import 'package:my_movie/features/movies/presentation/widgets/settings/settings_glass_card.dart';
import 'package:my_movie/features/movies/presentation/widgets/settings/settings_section_header.dart';
import 'package:url_launcher/url_launcher.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final settingsCubit = context.read<SettingsCubit>();
    final currentSettings = context.watch<SettingsCubit>().state;
    final isDark = currentSettings.themeMode == ThemeMode.dark;

    final bottom = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(t.settings.title),
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(20, 0, 20, bottom + 24),
        children: [
          const SizedBox(height: 16),
            SettingsGlassCard(
              child: Column(children: [
              ListTile(
                titleAlignment: ListTileTitleAlignment.top,
                minVerticalPadding: 12,
                leading: const Icon(Icons.translate_rounded, size: 22),
                title: Text(t.settings.language,
                    style: theme.textTheme.titleMedium),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final (code, label) in [
                        ('en', t.settings.lang_en),
                        ('ku', t.settings.lang_ku),
                        ('ar', t.settings.lang_ar),
                      ])
                        ChoiceChip(
                          label: Text(label),
                          selected: currentSettings.locale.languageCode == code,
                          showCheckmark: false,
                          backgroundColor: theme.colorScheme.surface,
                          onSelected: (_) => settingsCubit.changeLanguage(code),
                        ),
                    ],
                  ),
                ),
              ),
              const Divider(indent: 56),
              ListTile(
                titleAlignment: ListTileTitleAlignment.top,
                minVerticalPadding: 12,
                leading: Icon(
                    isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                    size: 22),
                title: Text(t.settings.appearance,
                    style: theme.textTheme.titleMedium),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final (dark, label) in [
                        (false, t.settings.theme_light),
                        (true, t.settings.theme_dark),
                      ])
                        ChoiceChip(
                          label: Text(label),
                          selected: isDark == dark,
                          showCheckmark: false,
                          backgroundColor: theme.colorScheme.surface,
                          onSelected: (_) {
                            if (isDark != dark) settingsCubit.toggleTheme();
                          },
                        ),
                    ],
                  ),
                ),
              ),
              ]),
            ),
            const SizedBox(height: 24),
            SettingsSectionHeader(title: t.settings.legal),
            const SizedBox(height: 8),
            PrivacyPolicyCard(theme: theme),
            const SizedBox(height: 24),
            SettingsSectionHeader(title: t.settings.support),
            const SizedBox(height: 8),
            SettingsGlassCard(
              child: ListTile(
                leading: const Icon(Icons.mail_rounded, size: 22),
                title: Text(t.settings.contact_us,
                    style: theme.textTheme.titleMedium),
                subtitle: Text(t.settings.email,
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.hintColor)),
                onTap: () => launchUrl(Uri(scheme: 'mailto', path: t.settings.email)),
              ),
            ),
          ],
        ),
    );
  }
}
