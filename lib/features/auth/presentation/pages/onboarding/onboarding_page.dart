// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:my_movie/core/localization/translations.dart';
import 'package:my_movie/core/theme/app_colors.dart';
import 'package:my_movie/core/utils/responsive.dart';
import 'package:my_movie/features/auth/presentation/blocs/auth_bloc.dart';
import 'package:my_movie/features/auth/presentation/blocs/auth_event.dart';
import 'package:my_movie/features/auth/presentation/widgets/onboarding/feature_card.dart';
import 'package:my_movie/features/auth/presentation/widgets/onboarding/onboarding_buttons.dart';
import 'package:my_movie/features/auth/presentation/widgets/onboarding/onboarding_settings_bar.dart';
import 'package:my_movie/features/movies/presentation/blocs/settings_cubit/settings_cubit.dart';
import 'package:my_movie/features/movies/presentation/blocs/settings_cubit/settings_state.dart';

class OnboardingPage extends StatelessWidget {
  const OnboardingPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocBuilder<SettingsCubit, SettingsState>(
      builder: (context, settingsState) {
        final isDark = settingsState.themeMode == ThemeMode.dark;

        return Scaffold(
          // Pinned, so the way forward is always on screen.
          bottomNavigationBar: SafeArea(
            minimum: const EdgeInsets.fromLTRB(24, 8, 24, 12),
            child: OnboardingButtons(
                    isDark: isDark,
                    onGetStarted: () => context.go('/login'),
                    onContinueAsGuest: () {
                      context
                          .read<AuthBloc>()
                          .add(const ContinueAsGuestRequested());
                      Future.microtask(() => context.go('/'));
                    },
                    getStartedText: t.auth.get_started,
                    continueGuestText: t.auth.continue_guest,
                  ),
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  const SizedBox(height: 8),
                  OnboardingSettingsBar(isDark: isDark),
                  SizedBox(height: AppSizing.hp(context, 3).clamp(12, 24)),
                  Padding(
                    padding: const EdgeInsets.all(6.0),
                    child: Image.asset("assets/icon.png", height: AppSizing.hp(context, 14).clamp(70, 140)),
                  ),
                  SizedBox(height: AppSizing.hp(context, 3).clamp(16, 24)),
                  Text(
                    t.auth.welcome_title,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.displayMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      letterSpacing: -1,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                  SizedBox(height: AppSizing.hp(context, 3).clamp(16, 24)),
                  FeatureCard(
                    icon: Icons.search_rounded,
                    color: theme.colorScheme.primary,
                    title: t.onboarding.features.browse.title,
                    description: t.onboarding.features.browse.desc,
                  ),
                  const SizedBox(height: 6),
                  FeatureCard(
                    icon: Icons.lightbulb_rounded,
                    color: AppColors.ratingGold,
                    title: t.onboarding.features.recommend.title,
                    description: t.onboarding.features.recommend.desc,
                  ),
                  const SizedBox(height: 6),
                  FeatureCard(
                    icon: Icons.favorite_rounded,
                    color: AppColors.favoriteRed,
                    title: t.onboarding.features.favorites.title,
                    description: t.onboarding.features.favorites.desc,
                  ),
                  const SizedBox(height: 6),
                  FeatureCard(
                    icon: Icons.bookmark_rounded,
                    color: AppColors.watchLaterGreen,
                    title: t.onboarding.features.watch_later.title,
                    description: t.onboarding.features.watch_later.desc,
                  ),
                  SizedBox(height: AppSizing.hp(context, 3).clamp(16, 24)),
                  Text(
                    t.auth.onboarding_subtitle,
                    textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.hintColor,
                        fontWeight: FontWeight.w400,
                      ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
