import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_movie/features/movies/domain/entities/movie.dart';
import 'package:my_movie/features/shows/presentation/blocs/show_bloc/show_bloc.dart';
import 'package:my_movie/features/shows/presentation/blocs/show_bloc/show_state.dart';
import 'package:my_movie/features/movies/presentation/widgets/hero_slider.dart';
import 'package:my_movie/features/movies/presentation/pages/shimmer_pages/hero_shimmer.dart';
import 'package:my_movie/features/movies/presentation/widgets/empty_state_widget.dart';
import 'package:my_movie/core/localization/translations.dart';
import 'package:my_movie/core/utils/locale_utils.dart';
import 'package:my_movie/features/shows/presentation/blocs/show_bloc/show_event.dart';
import 'package:my_movie/features/movies/presentation/blocs/settings_cubit/settings_cubit.dart';

class ShowHomeHeroSection extends StatelessWidget {
  final ValueChanged<Movie>? onMovieShown;

  const ShowHomeHeroSection({super.key, this.onMovieShown});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ShowBloc, ShowState>(
      builder: (context, state) {
        if (state is ShowLoading) {
          return const HeroShimmer();
        }
        if (state is ShowLoaded && state.shows.isNotEmpty) {
          return HeroSlider(
            movies: state.shows.take(6).toList(),
            onMovieShown: onMovieShown,
          );
        }
        final top = MediaQuery.paddingOf(context).top + 72;
        if (state is ShowError) {
          return Padding(
            padding: EdgeInsets.only(top: top),
            child: EmptyStateWidget(
              icon: Icons.error_outline_rounded,
              title: t.common.error_title,
              subtitle: t.errors.load_failed,
              actionLabel: t.common.retry,
              onAction: () => context.read<ShowBloc>().add(LoadShowsByCategory(
                  'Trending',
                  language: getTmdbLanguageCode(
                      context.read<SettingsCubit>().state.locale))),
            ),
          );
        }
        return Padding(
          padding: EdgeInsets.only(top: top),
          child: EmptyStateWidget(
            icon: Icons.tv_off_outlined,
            title: t.common.empty_list,
          ),
        );
      },
    );
  }
}
