import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:my_movie/core/localization/translations.dart';
import 'package:my_movie/core/utils/responsive.dart';

class PersonProfileHeader extends StatelessWidget {
  final String name;
  final String profilePath;
  final String knownFor;

  const PersonProfileHeader({
    super.key,
    required this.name,
    required this.profilePath,
    this.knownFor = '',
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // TMDB sends the job in English only; show it where it can be read.
    final job = knownFor == 'Directing'
        ? t.movie_detail.director
        : Localizations.localeOf(context).languageCode == 'en'
            ? knownFor
            : '';

    return Column(
      children: [
        Center(
            child: CircleAvatar(
              radius: 56,
              backgroundColor: theme.colorScheme.surfaceContainer,
              backgroundImage: profilePath.isNotEmpty
                  ? CachedNetworkImageProvider(
                      'https://image.tmdb.org/t/p/w185$profilePath')
                  : null,
              child: profilePath.isEmpty
                  ? Icon(Icons.person_rounded, size: 46, color: theme.hintColor)
                  : null,
            ),
        ),
        const SizedBox(height: 20),
        Text(name,
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineMedium
                ?.copyWith(fontWeight: FontWeight.w800)),
        if (job.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(job,
              style: theme.textTheme.labelMedium
                  ?.copyWith(color: theme.hintColor)),
        ],
      ],
    );
  }
}

class PersonDetailSkeleton extends StatelessWidget {
  const PersonDetailSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.surfaceContainer;
    final cardW = AppSizing.scale(context, 120).clamp(100.0, 160.0);
    Widget block(double w, double h) => Container(
        width: w,
        height: h,
        decoration: BoxDecoration(
            color: color, borderRadius: BorderRadius.circular(14)));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 24),
        block(160, 14),
        const SizedBox(height: 8),
        block(200, 14),
        const SizedBox(height: 24),
        for (var i = 0; i < 5; i++) ...[
          block(double.infinity, 14),
          const SizedBox(height: 8),
        ],
        const SizedBox(height: 16),
        SizedBox(
          height: (cardW - 10) / 0.68,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: 4,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (_, __) => block(cardW - 10, (cardW - 10) / 0.68),
          ),
        ),
      ],
    );
  }
}
