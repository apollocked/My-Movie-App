// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:my_movie/core/localization/translations.dart';
import 'package:my_movie/features/auth/presentation/blocs/auth_bloc.dart';
import 'package:my_movie/features/auth/presentation/blocs/auth_event.dart';
import 'package:my_movie/features/auth/presentation/widgets/onboarding/onboarding_buttons.dart';
import 'package:my_movie/features/auth/presentation/widgets/onboarding/onboarding_settings_bar.dart';
import 'package:my_movie/features/auth/presentation/widgets/onboarding/poster_wall.dart';
import 'package:my_movie/features/movies/presentation/blocs/settings_cubit/settings_cubit.dart';
import 'package:my_movie/features/movies/presentation/blocs/settings_cubit/settings_state.dart';

class OnboardingPage extends StatelessWidget {
  const OnboardingPage({super.key});

  @override
  Widget build(BuildContext context) {
    final background = Theme.of(context).scaffoldBackgroundColor;

    return BlocBuilder<SettingsCubit, SettingsState>(
      builder: (context, settingsState) {
        final isDark = settingsState.themeMode == ThemeMode.dark;

        return Scaffold(
          // Pinned, so the way forward is always on screen.
          bottomNavigationBar: SafeArea(
            minimum: const EdgeInsets.fromLTRB(20, 8, 20, 12),
            child: OnboardingButtons(
              isDark: isDark,
              onGetStarted: () => context.push('/login'),
              onContinueAsGuest: () {
                context.read<AuthBloc>().add(const ContinueAsGuestRequested());
                Future.microtask(() => context.go('/'));
              },
              getStartedText: t.auth.get_started,
              continueGuestText: t.auth.continue_guest,
            ),
          ),
          body: Stack(
            children: [
              // Ends behind the solid part of the fade, so no seam shows below.
              const Positioned.fill(bottom: 40, child: PosterWall()),
              // Keeps the theme and language controls readable over posters.
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: MediaQuery.paddingOf(context).top + 180,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        background.withValues(alpha: 0.95),
                        background.withValues(alpha: 0),
                      ],
                      stops: const [0.5, 1],
                    ),
                  ),
                ),
              ),
              LayoutBuilder(
                builder: (context, box) => SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: box.maxHeight),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        SafeArea(
                          bottom: false,
                          minimum: const EdgeInsets.symmetric(horizontal: 20),
                          child: Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: OnboardingSettingsBar(isDark: isDark),
                          ),
                        ),
                        _buildWelcome(context, background),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  /// Carries its own fade, so the text stays readable at any size.
  Widget _buildWelcome(BuildContext context, Color background) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 120, 20, 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            background.withValues(alpha: 0),
            background.withValues(alpha: 0.75),
            background,
          ],
          stops: const [0, 0.25, 0.42],
        ),
      ),
      child: Column(
        children: [
          Image.asset('assets/logo.png', height: 88),
          const SizedBox(height: 16),
          Text(
            t.auth.welcome_title,
            textAlign: TextAlign.center,
            style: theme.textTheme.displayMedium,
          ),
          const SizedBox(height: 8),
          Text(
            t.auth.onboarding_subtitle,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(color: theme.hintColor),
          ),
        ],
      ),
    );
  }
}
