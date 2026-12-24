import 'package:flutter/material.dart';
import 'package:my_movie/common/widgets/fade_in_up.dart';
import 'package:my_movie/core/theme/app_colors.dart';
import 'package:my_movie/core/utils/locale_utils.dart';
import 'package:my_movie/features/movies/domain/entities/movie.dart';
import 'package:my_movie/features/movies/presentation/widgets/release_countdown_badge.dart';
import 'movie_detail_bottom_actions.dart';
import 'play_trailer_button.dart';

/// What it is, then what you can do with it, then what it is about.
class MovieDetailInfo extends StatelessWidget {
  final Movie movie;
  final String? uid;
  final String? overview;
  final String? trailerKey;

  /// Holds the trailer button's place, so nothing jumps when it arrives.
  final bool loading;

  /// Runtime of a movie, number of seasons of a show.
  final String? length;

  const MovieDetailInfo({
    super.key,
    required this.movie,
    this.uid,
    this.overview,
    this.trailerKey,
    this.loading = false,
    this.length,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final year = movie.releaseDate.split('-').first;
    final full = overview ?? '';
    final about = full.isNotEmpty ? full : movie.overview;
    final meta = theme.textTheme.labelMedium?.copyWith(color: theme.hintColor);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(movie.title,
            style: theme.textTheme.headlineLarge
                ?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 12,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            if (ReleaseCountdownBadge.isUpcoming(movie))
              ReleaseCountdownBadge(movie: movie),
            if (movie.voteAverage > 0)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.star_rounded,
                      color: AppColors.ratingGold, size: 20),
                  const SizedBox(width: 4),
                  Text(movie.voteAverage.toStringAsFixed(1),
                      style: meta?.copyWith(color: theme.colorScheme.onSurface)),
                ],
              ),
            if (year.isNotEmpty) Text(year, style: meta),
            if (movie.originalLanguage.isNotEmpty)
              Text(movie.originalLanguage.toUpperCase(), style: meta),
            // Last: it arrives late and would push the others aside.
            if (length != null) FadeInUp(child: Text(length!, style: meta)),
          ],
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child: !loading && trailerKey == null
              ? const SizedBox(width: double.infinity)
              : Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    child: trailerKey == null
                        ? Container(
                            height: 52,
                            decoration: BoxDecoration(
                              color: theme.colorScheme.onSurface
                                  .withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(14),
                            ),
                          )
                        : PlayTrailerButton(trailerKey: trailerKey),
                  ),
                ),
        ),
        const SizedBox(height: 8),
        MovieDetailBottomActions(movie: movie, uid: uid),
        if (about.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text(about,
              textDirection: directionOf(about),
              style: theme.textTheme.bodyLarge?.copyWith(
                  height: 1.6,
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.8))),
        ],
      ],
    );
  }
}
