import 'package:flutter/material.dart';
import 'package:my_movie/core/localization/translations.dart';
import 'package:my_movie/core/theme/app_colors.dart';
import 'package:my_movie/core/utils/locale_utils.dart';
import 'package:my_movie/features/movies/presentation/widgets/release_countdown_badge.dart';

class EpisodeInfo extends StatelessWidget {
  final int seasonNum;
  final int epNum;
  final String title;
  final double rating;
  final int? runtime;
  final String airDate;

  const EpisodeInfo({
    super.key,
    required this.seasonNum,
    required this.epNum,
    required this.title,
    required this.rating,
    this.runtime,
    required this.airDate,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final meta = theme.textTheme.labelMedium?.copyWith(color: theme.hintColor);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title.isNotEmpty) ...[
          Text(
            title,
            style: theme.textTheme.headlineLarge
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
        ],
        Wrap(
          spacing: 12,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            if (ReleaseCountdownBadge.isUpcomingDate(airDate))
              ReleaseCountdownBadge.forDate(dateString: airDate),
            Text(
              '${t.movie_detail.show.season} $seasonNum · ${t.movie_detail.show.episode} $epNum',
              style: meta,
            ),
            if (rating > 0)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.star_rounded,
                      size: 20, color: AppColors.ratingGold),
                  const SizedBox(width: 4),
                  Text(rating.toStringAsFixed(1),
                      style: meta?.copyWith(color: theme.colorScheme.onSurface)),
                ],
              ),
            if (runtime != null && runtime! > 0) Text(t.movie_detail.show.minutes(runtime!), style: meta),
            if (airDate.isNotEmpty) Text(formatDate(context, airDate), style: meta),
          ],
        ),
      ],
    );
  }
}
