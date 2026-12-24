import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:my_movie/common/widgets/press_scale.dart';
import 'package:my_movie/features/movies/domain/entities/movie.dart';
import 'movie_poster_card.dart';

class MovieHorizontalList extends StatelessWidget {
  final List<Movie> movies;
  final double cardHeight;

  /// Big outlined 1, 2, 3… tucked behind each poster.
  final bool ranked;

  const MovieHorizontalList({
    super.key,
    required this.movies,
    this.cardHeight = 260,
    this.ranked = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: cardHeight,
      child: ListView.builder(
        padding: const EdgeInsetsDirectional.only(start: 20.0),
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: movies.length,
        itemBuilder: (context, index) {
          final movie = movies[index];
          final card = PressScale(
            child: GestureDetector(
              onTap: () => context.push(movie.route, extra: movie),
              child: MoviePosterCard(height: cardHeight, movie: movie),
            ),
          );
          if (!ranked) return card;
          return MergeSemantics(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                _RankNumber(index + 1, height: cardHeight),
                card,
              ],
            ),
          );
        },
      ),
    );
  }
}

class _RankNumber extends StatelessWidget {
  final int rank;
  final double height;

  const _RankNumber(this.rank, {required this.height});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // Narrower than its text, so the poster drawn next covers the last part.
    return Align(
      widthFactor: 0.7,
      heightFactor: 1,
      alignment: AlignmentDirectional.centerStart,
      child: Text(
        '$rank',
        // Artwork sized to the poster, not reading text.
        textScaler: TextScaler.noScaling,
        style: TextStyle(
          fontFamily: theme.textTheme.titleLarge?.fontFamily,
          fontWeight: FontWeight.w700,
          fontSize: height * 0.8,
          height: 1,
          letterSpacing: -4,
          foreground: Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2
            ..color = theme.hintColor.withValues(alpha: 0.55),
        ),
      ),
    );
  }
}
