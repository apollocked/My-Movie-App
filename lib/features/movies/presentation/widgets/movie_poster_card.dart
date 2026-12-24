import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../domain/entities/movie.dart';
import 'movie_actions_sheet.dart';
import 'card_rating_badge.dart';
import 'poster_hero.dart';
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

    final card = Container(
      width: fillWidth ? null : height * 0.68,
      margin: fillWidth
          ? EdgeInsets.zero
          : const EdgeInsetsDirectional.only(end: 12, bottom: 8),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(14),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned.fill(
              child: movie == null
                  ? const SizedBox.shrink()
                  : PosterHero(movie: movie!, child: _buildImage(theme))),
          if (movie != null) ...[
            PositionedDirectional(
                bottom: 12,
                start: 12,
                end: 12,
                child: Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: ReleaseCountdownBadge(movie: movie!))),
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

  Widget _buildImage(ThemeData theme) {
    final posterUrl = movie!.fullPosterUrl;
    // Decode at the card's pixel size, not the full download size.
    return LayoutBuilder(
        builder: (context, c) => CachedNetworkImage(
              imageUrl: posterUrl,
              fit: BoxFit.cover,
              memCacheWidth: c.maxWidth.isFinite
                  ? (c.maxWidth * MediaQuery.devicePixelRatioOf(context))
                      .round()
                  : null,
              placeholder: (_, __) => const SizedBox.shrink(),
              errorWidget: (_, __, ___) => Center(
                child:
                    Icon(Icons.movie_rounded, color: theme.hintColor, size: 32),
              ),
            ));
  }
}
