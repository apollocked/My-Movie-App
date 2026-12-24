import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:my_movie/common/widgets/press_scale.dart';
import 'package:my_movie/core/theme/app_colors.dart';
import 'package:my_movie/core/utils/locale_utils.dart';
import 'package:my_movie/features/movies/domain/entities/movie.dart';
import 'package:my_movie/features/movies/presentation/widgets/home/genre_tiles.dart';
import 'package:my_movie/features/movies/presentation/widgets/movie_actions_sheet.dart';
import 'package:my_movie/features/movies/presentation/widgets/watch_later_button.dart';

/// Wide still with the release date, title, genres and a save button.
class ComingSoonCard extends StatelessWidget {
  static const width = 286.0;

  final Movie movie;
  const ComingSoonCard({super.key, required this.movie});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final date = DateTime.tryParse(movie.releaseDate);
    final genres = movie.genreIds.map(genreName).nonNulls.take(2).join(' · ');
    final small = theme.textTheme.labelSmall;

    return SizedBox(
      width: width,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PressScale(
            child: Semantics(
              button: true,
              label: movie.title,
              child: GestureDetector(
                onTap: () => context.push(movie.route, extra: movie),
                onLongPress: () => showMovieActionsSheet(context, movie),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: AspectRatio(
                    aspectRatio: 16 / 9,
                    child: ColoredBox(
                      color: theme.colorScheme.surfaceContainer,
                      child: CachedNetworkImage(
                        // Titles far from release often have no still yet.
                        imageUrl: movie.backdropPath.isEmpty
                            ? movie.fullPosterUrl
                            : movie.fullBackdropUrl,
                        fit: BoxFit.cover,
                        memCacheWidth:
                            (width * MediaQuery.devicePixelRatioOf(context))
                                .round(),
                        errorWidget: (_, __, ___) => Center(
                            child: Icon(Icons.movie_rounded,
                                color: theme.hintColor, size: 32)),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (date != null)
                      Text(
                          formatDate(context, movie.releaseDate),
                          style: small?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: dark
                                  ? AppColors.ratingGold
                                  : theme.hintColor)),
                    ExcludeSemantics(
                      child: Text(movie.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleSmall?.copyWith(
                              color: theme.colorScheme.onSurface,
                              fontWeight: FontWeight.w700)),
                    ),
                    if (genres.isNotEmpty)
                      Text(genres,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: small?.copyWith(color: theme.hintColor)),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              WatchLaterButton(
                movie: movie,
                foreground: theme.colorScheme.onSurface,
                background: theme.colorScheme.surfaceContainer,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
