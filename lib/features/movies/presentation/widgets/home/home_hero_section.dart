import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_movie/features/movies/domain/entities/movie.dart';
import 'package:my_movie/features/movies/presentation/blocs/movie_bloc/movie_bloc.dart';
import 'package:my_movie/features/movies/presentation/blocs/movie_bloc/movie_state.dart';
import 'package:my_movie/features/movies/presentation/widgets/hero_slider.dart';
import 'package:my_movie/features/movies/presentation/pages/shimmer_pages/hero_shimmer.dart';
import 'package:my_movie/features/movies/presentation/widgets/empty_state_widget.dart';
import 'package:my_movie/core/localization/translations.dart';
import 'package:my_movie/core/utils/locale_utils.dart';
import 'package:my_movie/features/movies/presentation/blocs/movie_bloc/movie_event.dart';
import 'package:my_movie/features/movies/presentation/blocs/settings_cubit/settings_cubit.dart';
import 'package:my_movie/features/shows/presentation/blocs/show_bloc/show_bloc.dart';
import 'package:my_movie/features/shows/presentation/blocs/show_bloc/show_state.dart';

class HomeHeroSection extends StatelessWidget {
  /// All: movies and shows take turns.
  final bool withShows;
  final ValueChanged<Movie>? onMovieShown;

  const HomeHeroSection({super.key, this.withShows = false, this.onMovieShown});

  @override
  Widget build(BuildContext context) {
    final shows = withShows ? context.watch<ShowBloc>().state : null;
    return BlocBuilder<MovieBloc, MovieState>(
      builder: (context, state) {
        if (state is MovieLoading || shows is ShowLoading) {
          return const HeroShimmer();
        }
        if (state is MovieLoaded && state.movies.isNotEmpty) {
          return HeroSlider(
            movies: shows is ShowLoaded
                ? [
                    for (var i = 0; i < 3; i++) ...[
                      ...state.movies.skip(i).take(1),
                      ...shows.shows.skip(i).take(1),
                    ],
                  ]
                : state.movies.take(6).toList(),
            onMovieShown: onMovieShown,
          );
        }
        final top = MediaQuery.paddingOf(context).top + 72;
        if (state is MovieError) {
          return Padding(
            padding: EdgeInsets.only(top: top),
            child: EmptyStateWidget(
              icon: Icons.error_outline_rounded,
              title: t.common.error_title,
              subtitle: t.errors.load_failed,
              actionLabel: t.common.retry,
              onAction: () => context.read<MovieBloc>().add(LoadMoviesByCategory(
                  'Trending',
                  language: getTmdbLanguageCode(
                      context.read<SettingsCubit>().state.locale))),
            ),
          );
        }
        return Padding(
          padding: EdgeInsets.only(top: top),
          child: EmptyStateWidget(
            icon: Icons.movie_outlined,
            title: t.common.empty_list,
          ),
        );
      },
    );
  }
}
