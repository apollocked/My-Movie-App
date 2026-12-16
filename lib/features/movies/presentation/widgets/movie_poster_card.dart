import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:my_movie/core/theme/app_colors.dart';
import '../../domain/entities/movie.dart';
import 'movie_actions_sheet.dart';
import 'card_rating_badge.dart';
import 'release_countdown_badge.dart';

class MoviePosterCard extends StatelessWidget {
  final double height;
  final Movie? movie;
  final bool fillWidth;

  const MoviePosterCard(
      {super.key, this.height = 260, this.movie, this.fillWidth = false});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final card = Container(
      width: fillWidth ? null : height * 0.68,
      margin: fillWidth
          ? EdgeInsets.zero
          : const EdgeInsetsDirectional.only(end: 12, bottom: 8),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(14),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned.fill(child: _buildImage(isDark, theme)),
          if (movie != null) ...[
            Positioned(
                bottom: 12,
                right: 12,
                child: ReleaseCountdownBadge(movie: movie!)),
            if (movie!.voteAverage > 0)
              CardRatingBadge(
                movie: movie!, rating: movie!.voteAverage.toStringAsFixed(1)),
          ],
        ],
      ),
    );
    if (movie == null) return card;
    return Semantics(
      label: movie!.title,
      child: GestureDetector(
        onLongPress: movie!.isPerson ? null : () => showMovieActionsSheet(context, movie!),
        child: card,
      ),
    );
  }

  Widget _buildImage(bool isDark, ThemeData theme) {
    final posterUrl = movie?.fullPosterUrl ??
        'https://images.unsplash.com/photo-1536440136628-849c177e76a1?w=500';
    // Decode at the card's pixel size, not the full download size.
    return LayoutBuilder(
        builder: (context, c) => CachedNetworkImage(
              imageUrl: posterUrl,
              fit: BoxFit.cover,
              memCacheWidth: c.maxWidth.isFinite
                  ? (c.maxWidth * MediaQuery.devicePixelRatioOf(context))
                      .round()
                  : null,
              placeholder: (_, __) => Container(
                color: isDark
                    ? AppColors.darkSurfaceVariant
                    : AppColors.lightSurfaceVariant,
              ),
              errorWidget: (_, __, ___) => Container(
                color: isDark
                    ? AppColors.darkSurfaceVariant
                    : AppColors.lightSurfaceVariant,
                child:
                    Icon(Icons.movie_rounded, color: theme.hintColor, size: 32),
              ),
            ));
  }
}
