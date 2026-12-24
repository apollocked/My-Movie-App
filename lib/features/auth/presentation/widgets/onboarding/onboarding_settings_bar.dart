import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_movie/core/localization/translations.dart';
import 'package:my_movie/features/movies/presentation/blocs/settings_cubit/settings_cubit.dart';

class OnboardingSettingsBar extends StatelessWidget {
  final bool isDark;

  const OnboardingSettingsBar({
    super.key,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            // The icon itself sits on the page margin.
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            alignment: AlignmentDirectional.centerStart,
            tooltip: t.settings.dark_mode,
            onPressed: () => context.read<SettingsCubit>().toggleTheme(),
            icon: Icon(
              isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
              color: scheme.onSurfaceVariant,
            ),
          ),
          DropdownButton<String>(
            value: Localizations.localeOf(context).languageCode,
            underline: const SizedBox(),
            icon: Padding(
              padding: const EdgeInsetsDirectional.only(start: 8),
              child: Icon(Icons.language_rounded,
                  size: 20, color: scheme.onSurfaceVariant),
            ),
            dropdownColor: scheme.surfaceContainerHigh,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: scheme.onSurface,
              fontWeight: FontWeight.w600,
            ),
            items: [
              DropdownMenuItem(value: 'en', child: Text(t.settings.lang_en)),
              DropdownMenuItem(value: 'ku', child: Text(t.settings.lang_ku)),
              DropdownMenuItem(value: 'ar', child: Text(t.settings.lang_ar)),
            ],
            onChanged: (value) {
              if (value != null) {
                context.read<SettingsCubit>().changeLanguage(value);
              }
            },
          ),
        ],
      ),
    );
  }
}
