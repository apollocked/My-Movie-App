import 'package:flutter/material.dart';
import 'package:my_movie/core/network/api_client.dart';
import 'package:my_movie/core/localization/translations.dart';
import 'package:my_movie/features/movies/presentation/widgets/category_row.dart';
import 'package:my_movie/features/movies/presentation/widgets/home/genre_tiles.dart';
import 'package:my_movie/features/movies/presentation/widgets/release_countdown_badge.dart';
import 'package:my_movie/features/movies/presentation/widgets/watch_later_builder.dart';
import 'package:my_movie/features/shows/presentation/cubit/content_type_cubit.dart';

/// Every Home row under Watch Later, each with one job.
class HomeCategoriesSection extends StatelessWidget {
  final ApiClient apiClient;
  final ContentType type;

  const HomeCategoriesSection(
      {super.key, required this.apiClient, required this.type});

  @override
  Widget build(BuildContext context) {
    final tv = type == ContentType.shows;
    final kind = switch (type) {
      ContentType.all => 'all',
      ContentType.movies => 'movie',
      ContentType.shows => 'tv',
    };
    final tomorrow = DateTime.now()
        .add(const Duration(days: 1))
        .toIso8601String()
        .substring(0, 10);

    final rows = [
      _row(t.home.top_10, '/trending/$kind/week', RowLayout.top10),
      _row(t.home.trending, '/trending/$kind/day'),
      _becauseYouSaved(),
      // TMDB has no mixed list of upcoming titles, so All shows films.
      _row(
          t.home.coming_soon,
          tv
              ? '/discover/tv?sort_by=popularity.desc&first_air_date.gte=$tomorrow'
              : '/discover/movie?sort_by=popularity.desc&primary_release_date.gte=$tomorrow',
          RowLayout.comingSoon),
      ...switch (type) {
        ContentType.all => const <Widget>[],
        ContentType.movies => [
            _row(t.home.top_rated, '/movie/top_rated'),
            _row(t.home.now_playing, '/movie/now_playing'),
            _row(t.home.popular, '/movie/popular'),
          ],
        ContentType.shows => [
            _row(t.tv.top_rated, '/tv/top_rated'),
            _row(t.tv.popular, '/tv/popular'),
            _row(t.tv.airing_today, '/tv/airing_today'),
            _row(t.tv.on_the_air, '/tv/on_the_air'),
          ],
      },
      GenreTiles(tv: tv),
    ];
    // Sliver: rows build (and fetch) only when scrolled near the screen.
    return SliverList.builder(
      itemCount: rows.length,
      itemBuilder: (_, i) => rows[i],
    );
  }

  Widget _row(String title, String endpoint,
          [RowLayout layout = RowLayout.posters]) =>
      CategoryRow(
          key: ValueKey(endpoint),
          apiClient: apiClient,
          title: title,
          endpoint: endpoint,
          layout: layout);

  Widget _becauseYouSaved() => WatchLaterBuilder(
        builder: (context, saved) {
          final seed = saved
              .where(
                  (m) => type.includes(m) && !ReleaseCountdownBadge.isUpcoming(m))
              .firstOrNull;
          if (seed == null) return const SizedBox.shrink();
          return _row(t.home.because_you_saved(seed.title),
              '/${seed.isShow ? 'tv' : 'movie'}/${seed.id}/recommendations');
        },
      );
}
