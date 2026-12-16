import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_movie/core/localization/translations.dart';
import 'package:my_movie/features/movies/presentation/blocs/settings_cubit/settings_cubit.dart';
import 'package:my_movie/features/movies/presentation/widgets/settings/privacy_policy_card.dart';
import 'package:my_movie/features/movies/presentation/widgets/settings/settings_glass_card.dart';
import 'package:my_movie/features/movies/presentation/widgets/settings/settings_section_header.dart';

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
        padding: EdgeInsets.fromLTRB(24, 0, 24, bottom + 120),
        children: [
          const SizedBox(height: 32),
            SettingsGlassCard(
              child: Column(children: [
              ListTile(
                leading: const Icon(Icons.translate_rounded, size: 22),
                title: Text(t.settings.language,
                    style: theme.textTheme.titleMedium),
                trailing: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: DropdownButton<String>(
                    value: currentSettings.locale.languageCode,
                    underline: const SizedBox(),
                    isDense: true,
                    icon: Icon(Icons.keyboard_arrow_down_rounded,
                        color: theme.hintColor, size: 20),
                    dropdownColor: theme.colorScheme.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(14),
                    items: [
                      DropdownMenuItem(
                          value: 'en', child: Text(t.settings.lang_en)),
                      DropdownMenuItem(
                          value: 'ku', child: Text(t.settings.lang_ku)),
                      DropdownMenuItem(
                          value: 'ar', child: Text(t.settings.lang_ar)),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        settingsCubit.changeLanguage(value);
                      }
                    },
                  ),
                ),
              ),
              const Divider(indent: 56),
              SwitchListTile(
                value: isDark,
                onChanged: (value) {
                  settingsCubit.toggleTheme();
                },
                title: Text(t.settings.dark_mode,
                    style: theme.textTheme.titleMedium),
                secondary: Icon(
                    isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                    size: 22),
              ),
              ]),
            ),
            const SizedBox(height: 32),
            SettingsSectionHeader(title: t.settings.legal),
            const SizedBox(height: 16),
            PrivacyPolicyCard(theme: theme),
            const SizedBox(height: 32),
            SettingsSectionHeader(title: t.settings.support),
            const SizedBox(height: 16),
            SettingsGlassCard(
              child: ListTile(
                leading: const Icon(Icons.mail_rounded, size: 22),
                title: Text(t.settings.contact_us,
                    style: theme.textTheme.titleMedium),
                subtitle: Text(t.settings.email,
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.hintColor)),
                onTap: () {},
              ),
            ),
          ],
        ),
    );
  }
}
