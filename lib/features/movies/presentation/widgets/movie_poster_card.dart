import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:my_movie/core/utils/locale_utils.dart';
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
          // A face alone does not say who it is.
          if (movie != null && movie!.isPerson && movie!.posterPath.isNotEmpty)
            PositionedDirectional(
              bottom: 0,
              start: 0,
              end: 0,
              child: Container(
                padding: const EdgeInsets.fromLTRB(10, 24, 10, 10),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Colors.black87],
                  ),
                ),
                child: _name(theme, Colors.white),
              ),
            ),
          if (movie != null) ...[
            PositionedDirectional(
                bottom: 12,
                start: 12,
                end: 12,
                child: Align(
                    alignment: AlignmentDirectional.centerEnd,
                    // Shrinks on narrow cards instead of cutting the number.
                    child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: ReleaseCountdownBadge(
                            movie: movie!, compact: true)))),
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

  // The card already has the title as its label for screen readers.
  Widget _name(ThemeData theme, Color color, {int maxLines = 2}) =>
      ExcludeSemantics(
        child: Text(movie!.title,
            textDirection: directionOf(movie!.title),
            maxLines: maxLines,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: theme.textTheme.labelMedium
                ?.copyWith(color: color, fontWeight: FontWeight.w600)),
      );

  Widget _buildImage(ThemeData theme) {
    final noPoster = Center(
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(movie!.isPerson ? Icons.person_rounded : Icons.movie_rounded,
                color: theme.hintColor, size: 32),
            const SizedBox(height: 6),
            Flexible(child: _name(theme, theme.colorScheme.onSurface, maxLines: 4)),
          ],
        ),
      ),
    );
    if (movie!.posterPath.isEmpty) return noPoster;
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
              errorWidget: (_, __, ___) => noPoster,
            ));
  }
}
