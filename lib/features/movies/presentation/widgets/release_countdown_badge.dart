import 'package:flutter/material.dart';
import 'package:my_movie/core/localization/translations.dart';
import 'package:my_movie/features/movies/domain/entities/movie.dart';

class ReleaseCountdownBadge extends StatelessWidget {
  final String dateString;

  /// On a poster: only the days, the full text does not fit.
  final bool compact;

  ReleaseCountdownBadge({super.key, required Movie movie, this.compact = false})
      : dateString = movie.releaseDate;

  const ReleaseCountdownBadge.forDate({super.key, required this.dateString})
      : compact = false;

  static int? _daysUntil(String dateStr) {
    if (dateStr.isEmpty) return null;
    final date = DateTime.tryParse(dateStr);
    if (date == null) return null;
    final diff = date.difference(DateTime.now()).inDays;
    return diff >= 0 ? diff : null;
  }

  static bool isUpcoming(Movie movie) => _daysUntil(movie.releaseDate) != null;

  static bool isUpcomingDate(String dateString) =>
      _daysUntil(dateString) != null;

  @override
  Widget build(BuildContext context) {
    final days = _daysUntil(dateString);
    if (days == null) return const SizedBox.shrink();
    final left = days == 0
        ? t.movie_detail.release_today
        : days == 1
            ? t.movie_detail.release_1_day
            : '$days ${t.movie_detail.release_days}';
    final full = '${t.home.upcoming} · $left';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.schedule_rounded,
              color: Colors.white, size: 12),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              compact ? left : full,
              semanticsLabel: full,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.3,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

