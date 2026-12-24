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

    // Rows so far, so that each next one can lead with other titles.
    final above = <String>[];
    Widget row(String title, String endpoint,
        [RowLayout layout = RowLayout.posters]) {
      final row = _row(title, endpoint, [...above], layout);
      above.add(endpoint);
      return row;
    }

    final rows = [
      row(t.home.top_10, '/trending/$kind/week', RowLayout.top10),
      row(t.home.trending, '/trending/$kind/day'),
      _becauseYouSaved([...above]),
      // TMDB has no mixed list of upcoming titles, so All shows films.
      row(
          t.home.coming_soon,
          tv
              ? '/discover/tv?sort_by=popularity.desc&first_air_date.gte=$tomorrow'
              : '/discover/movie?sort_by=popularity.desc&primary_release_date.gte=$tomorrow',
          RowLayout.comingSoon),
      ...switch (type) {
        ContentType.all => const <Widget>[],
        ContentType.movies => [
            row(t.home.top_rated, '/movie/top_rated'),
            row(t.home.now_playing, '/movie/now_playing'),
            row(t.home.popular, '/movie/popular'),
          ],
        ContentType.shows => [
            row(t.tv.top_rated, '/tv/top_rated'),
            row(t.tv.popular, '/tv/popular'),
            row(t.tv.airing_today, '/tv/airing_today'),
            row(t.tv.on_the_air, '/tv/on_the_air'),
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

  Widget _row(String title, String endpoint, List<String> above,
          [RowLayout layout = RowLayout.posters]) =>
      CategoryRow(
          key: ValueKey(endpoint),
          apiClient: apiClient,
          title: title,
          endpoint: endpoint,
          layout: layout,
          // Coming soon keeps its order: a big release must not go missing there.
          above: layout == RowLayout.comingSoon ? const [] : above);

  Widget _becauseYouSaved(List<String> above) => WatchLaterBuilder(
        builder: (context, saved) {
          final seed = saved
              .where(
                  (m) => type.includes(m) && !ReleaseCountdownBadge.isUpcoming(m))
              .firstOrNull;
          if (seed == null) return const SizedBox.shrink();
          return _row(t.home.because_you_saved(seed.title),
              '/${seed.isShow ? 'tv' : 'movie'}/${seed.id}/recommendations',
              above);
        },
      );
}
