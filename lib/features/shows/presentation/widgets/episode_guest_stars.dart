import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:go_router/go_router.dart';
import 'package:my_movie/common/widgets/press_scale.dart';
import 'package:my_movie/core/localization/translations.dart';
import 'package:my_movie/core/utils/locale_utils.dart';
import 'package:my_movie/core/utils/responsive.dart';

class EpisodeGuestStars extends StatelessWidget {
  final List<dynamic> guestStars;
  final List<dynamic> crew;

  const EpisodeGuestStars({
    super.key,
    required this.guestStars,
    required this.crew,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          t.movie_detail.cast,
          style: theme.textTheme.titleMedium
              ?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 100 + MediaQuery.textScalerOf(context).scale(44),
          child: ListView.builder(
            clipBehavior: Clip.none,
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: guestStars.length + crew.length,
            itemBuilder: (context, index) {
              final isGuest = index < guestStars.length;
              final person = isGuest
                  ? guestStars[index] as Map<String, dynamic>
                  : crew[index - guestStars.length]
                      as Map<String, dynamic>;
              final name = person['name'] as String? ?? '';
              final profilePath = person['profile_path'] as String? ?? '';
              final role = isGuest
                  ? (person['character'] as String? ?? '')
                  : (person['job'] as String? ?? '');

              final item = Container(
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
                    Text(
                      name,
                      textDirection: directionOf(name),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.labelSmall
                          ?.copyWith(
                              color: theme.colorScheme.onSurface,
                              fontWeight: FontWeight.w600),
                    ),
                    if (role.isNotEmpty)
                      Text(
                        role,
                        textDirection: directionOf(role),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.hintColor,
                            fontWeight: FontWeight.w400),
                      ),
                  ],
                ),
              );
              if (!isGuest) return item;
              return PressScale(
                  child: GestureDetector(
                onTap: () => context.push('/person/${person['id']}',
                    extra: {'name': name, 'profilePath': profilePath}),
                child: item,
              ));
            },
          ),
        ),
      ],
    );
  }
}
