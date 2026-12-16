import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:my_movie/common/widgets/press_scale.dart';
import 'package:my_movie/core/utils/responsive.dart';
import 'package:my_movie/features/movies/domain/entities/movie.dart';
import '../movie_poster_card.dart';
import '../actor_detail/actor_section_header.dart';

class CreditHorizontalList extends StatelessWidget {
  final String label;
  final List<Movie> items;
  final bool isTv;

  const CreditHorizontalList({
    super.key,
    required this.label,
    required this.items,
    this.isTv = false,
  });

  @override
  Widget build(BuildContext context) {
    final cardW = AppSizing.scale(context, 120).clamp(100.0, 160.0);
    final cardH = cardW * 1.5 + 46; // poster plus a two-line title

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 28),
        ActorSectionHeader(title: '$label (${items.length})'),
        const SizedBox(height: 16),
        SizedBox(
          height: cardH,
          child: ListView.builder(
            clipBehavior: Clip.none,
            scrollDirection: Axis.horizontal,
            itemCount: items.length,
            itemBuilder: (context, index) {
              final movie = items[index];
              return PressScale(
                child: GestureDetector(
                  onTap: () {
                    if (isTv) {
                      context.push('/show/${movie.id}', extra: movie);
                    } else {
                      context.push('/movie/${movie.id}', extra: movie);
                    }
                  },
                  child: SizedBox(
                    width: cardW,
                    child: Padding(
                      padding: const EdgeInsetsDirectional.only(end: 10),
                      child: Column(children: [
                        Expanded(
                            child:
                                MoviePosterCard(movie: movie, fillWidth: true)),
                        const SizedBox(height: 6),
                        SizedBox(height: 40, child: Text(movie.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: Theme.of(context)
                                .textTheme
                                .labelSmall
                                ?.copyWith(fontWeight: FontWeight.w500))),
                      ]),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
