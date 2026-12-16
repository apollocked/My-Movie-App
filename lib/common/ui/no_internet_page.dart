import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:my_movie/common/widgets/animated_button.dart';
import 'package:my_movie/core/network/connectivity_cubit/connectivity_cubit.dart';
import 'package:my_movie/core/localization/translations.dart';
import 'package:my_movie/common/ui/no_internet_tips_card.dart';
import 'package:my_movie/common/ui/no_internet_retry_section.dart';

class NoInternetPage extends StatelessWidget {
  const NoInternetPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    return Scaffold(
      body: BlocListener<ConnectivityCubit, ConnectivityState>(
        listener: (context, state) {
          if (state is ConnectivityOnline) {
            Navigator.of(context).pop();
          }
        },
        child: Center(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainer,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.wifi_off_rounded,
                      size: 56,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 32),
                  Text(
                    t.connectivity.title,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: theme.colorScheme.onSurface,
                        ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    t.connectivity.description,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyLarge?.copyWith(
                          color: theme.hintColor,
                          height: 1.5,
                        ),
                  ),
                  const SizedBox(height: 32),
                  NoInternetTipsCard(isDarkMode: isDarkMode),
                  const SizedBox(height: 28),
                  AnimatedButton(
                    text: t.connectivity.browse_watch_later,
                    onPressed: () => context.go('/collection/watch_later'),
                    icon: Icons.bookmark_outline_rounded,
                    borderColor: theme.dividerColor,
                    borderRadius: 14,
                  ),
                  const SizedBox(height: 16),
                  NoInternetRetrySection(isDarkMode: isDarkMode),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
