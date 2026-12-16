import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:my_movie/features/auth/presentation/blocs/auth_bloc.dart';
import 'package:my_movie/features/auth/presentation/blocs/auth_event.dart';
import 'package:my_movie/features/auth/presentation/blocs/auth_state.dart';
import 'package:my_movie/core/localization/translations.dart';
import '../widgets/guest_profile_view.dart';
import '../widgets/library_sections.dart';
import '../widgets/profile_user_header.dart';
import '../widgets/profile_widgets.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final bottom = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        titleSpacing: 20,
        title: Text(t.cinema.nav_library,
            style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800)),
        actions: [
          IconButton(
            tooltip: t.settings.title,
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push('/settings'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          child: BlocBuilder<AuthBloc, AuthState>(
            builder: (context, state) {
              if (state is AuthLoading) {
                return const SizedBox.shrink();
              }
              // Guests save on the device, so show that before the sign-in pitch.
              if (state is AuthGuest) {
                return const Column(children: [
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20),
                    child: LibrarySections(),
                  ),
                  GuestProfileView(),
                ]);
              }
              if (state is Authenticated) {
                final user = state.user;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ProfileUserHeader(theme: theme, email: user.email),
                      const SizedBox(height: 20),
                      const LibrarySections(showWhenEmpty: true),
                      const SizedBox(height: 8),
                      ProfileSectionHeader(title: t.profile.account),
                      const SizedBox(height: 16),
                      ProfileTile(
                        icon: Icons.logout_rounded,
                        title: t.profile.logout,
                        isDestructive: true,
                        onTap: () => showDialog(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: Text(t.profile.logout),
                            content: Text(t.profile.logout_confirm),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.of(ctx).pop(),
                                child: Text(t.common.cancel),
                              ),
                              FilledButton(
                                style: FilledButton.styleFrom(
                                  backgroundColor: theme.colorScheme.error,
                                  foregroundColor: theme.colorScheme.onError,
                                ),
                                onPressed: () {
                                  Navigator.of(ctx).pop();
                                  context
                                      .read<AuthBloc>()
                                      .add(const LogoutRequested());
                                },
                                child: Text(t.profile.logout),
                              ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(height: bottom + 120),
                    ],
                  ),
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ),
      ),
    );
  }
}
