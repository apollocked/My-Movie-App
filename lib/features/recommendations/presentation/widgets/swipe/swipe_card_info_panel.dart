import 'package:flutter/material.dart';
import 'package:my_movie/core/theme/app_colors.dart';
import 'package:my_movie/core/utils/locale_utils.dart';
import 'package:my_movie/features/movies/domain/entities/movie.dart';

/// Title, rating and a short overview on top of the full-bleed poster.
class SwipeCardInfoPanel extends StatelessWidget {
  final Movie movie;
  final String? fullOverview;

  const SwipeCardInfoPanel({super.key, required this.movie, this.fullOverview});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final full = fullOverview ?? '';
    final overview = full.isNotEmpty ? full : movie.overview;

    // Fixed light-on-dark colours: this always sits on a poster image.
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 72, 20, 20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.transparent,
            Colors.black.withValues(alpha: 0.7),
            Colors.black.withValues(alpha: 0.95),
          ],
          stops: [0, 0.4, 1],
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(movie.title,
              style: text.headlineLarge
                  ?.copyWith(color: Colors.white, fontWeight: FontWeight.w800),
              maxLines: 2,
              overflow: TextOverflow.ellipsis),
          const SizedBox(height: 6),
          Row(
            children: [
              if (movie.voteAverage > 0) ...[
                const Icon(Icons.star_rounded, color: AppColors.ratingGold, size: 18),
                const SizedBox(width: 4),
                Text(movie.voteAverage.toStringAsFixed(1),
                    style: text.labelLarge?.copyWith(color: Colors.white)),
                const SizedBox(width: 12),
              ],
              if (movie.releaseDate.length >= 4)
                Text(movie.releaseDate.substring(0, 4),
                    style: text.labelLarge?.copyWith(color: Colors.white70)),
            ],
          ),
          if (overview.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(overview,
                textDirection: directionOf(overview),
                textAlign: Directionality.of(context) == TextDirection.rtl
                    ? TextAlign.right
                    : TextAlign.left,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: text.bodyMedium?.copyWith(color: Colors.white70)),
          ],
        ],
      ),
    );
  }
}
