import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:go_router/go_router.dart';
import 'package:my_movie/common/widgets/press_scale.dart';
import 'package:my_movie/core/localization/translations.dart';
import 'package:my_movie/core/utils/locale_utils.dart';
import 'package:my_movie/core/utils/responsive.dart';

class CastSection extends StatelessWidget {
  final List<dynamic> cast;
  final List<dynamic> crew;

  const CastSection({super.key, required this.cast, required this.crew});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final directors = crew.where((c) => c['job'] == 'Director').toList();
    if (cast.isEmpty && directors.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (directors.isNotEmpty) Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _buildSectionHeader(theme, t.movie_detail.director),
          const SizedBox(height: 12),
          ...directors.map((d) {
            final name = d['name'] as String? ?? '';
            final personId = (d['id'] as num?)?.toInt() ?? 0;
            final profilePath = d['profile_path'] as String? ?? '';
            return PressScale(
                child: GestureDetector(
              onTap: () => context.push('/director/$personId',
                  extra: {'name': name, 'profilePath': profilePath}),
              child: Container(
                margin: const EdgeInsets.only(bottom: 6),
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainer,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 16,
                      backgroundColor:
                          theme.disabledColor.withValues(alpha: 0.2),
                      backgroundImage: profilePath.isNotEmpty
                          ? CachedNetworkImageProvider(
                              'https://image.tmdb.org/t/p/w185$profilePath')
                          : null,
                      child: profilePath.isEmpty
                          ? Icon(Icons.person_rounded,
                              size: 16, color: theme.hintColor)
                          : null,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(name,
                          style: theme.textTheme.titleSmall
                              ?.copyWith(fontWeight: FontWeight.w600)),
                    ),
                    Icon(Icons.chevron_right_rounded,
                        size: 18, color: theme.hintColor),
                  ],
                ),
              ),
            ));
          }),
          const SizedBox(height: 20),
        ])),
        if (cast.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: _buildSectionHeader(theme, t.movie_detail.cast),
          ),
          const SizedBox(height: 12),
          SizedBox(
            // Grows with the text scale so names are not clipped.
            height: 100 + MediaQuery.textScalerOf(context).scale(44),
            child: ListView.builder(
              padding: const EdgeInsetsDirectional.only(start: 20),
              clipBehavior: Clip.none,
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              itemCount: cast.length > 10 ? 10 : cast.length,
              itemBuilder: (context, index) {
                final person = cast[index];
                final profilePath = person['profile_path'] as String? ?? '';
                final name = person['name'] as String? ?? '';
                final character = person['character'] as String? ?? '';
                final personId = (person['id'] as num?)?.toInt() ?? 0;

                return PressScale(
                    child: GestureDetector(
                  onTap: () => context.push('/person/$personId',
                      extra: {'name': name, 'profilePath': profilePath}),
                  child: Container(
                    width: AppSizing.wp(context, 22).clamp(80, 130),
                    margin: const EdgeInsetsDirectional.only(end: 10),
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 36,
                          backgroundColor: theme.colorScheme.surfaceContainer,
                          backgroundImage: profilePath.isNotEmpty
                              ? CachedNetworkImageProvider(
                                  'https://image.tmdb.org/t/p/w185$profilePath')
                              : null,
                          child: profilePath.isEmpty
                              ? Icon(Icons.person_rounded,
                                  size: 28, color: theme.hintColor)
                              : null,
                        ),
                        const SizedBox(height: 6),
                        Text(name,
                            textDirection: directionOf(name),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: Theme.of(context)
                                .textTheme
                                .labelSmall
                                ?.copyWith(
                                    color: theme.colorScheme.onSurface,
                                    fontWeight: FontWeight.w600)),
                        if (character.isNotEmpty)
                          Text(character,
                              textDirection: directionOf(character),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: Theme.of(context)
                                  .textTheme
                                  .labelSmall
                                  ?.copyWith(
                                      color: theme.hintColor,
                                      fontWeight: FontWeight.w400)),
                      ],
                    ),
                  ),
                ));
              },
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildSectionHeader(ThemeData theme, String title) {
    return Row(
      children: [
        Flexible(
            child: Text(title,
                style: theme.textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w800))),
      ],
    );
  }
}
