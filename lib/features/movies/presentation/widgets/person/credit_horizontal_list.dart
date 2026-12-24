import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:my_movie/common/widgets/press_scale.dart';
import 'package:my_movie/core/utils/locale_utils.dart';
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
    final titleH = MediaQuery.textScalerOf(context).scale(40);
    final cardH = (cardW - 10) / 0.68 + 6 + titleH; // 0.68 poster plus a two-line title

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 24),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: ActorSectionHeader(title: '$label (${items.length})'),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: cardH,
          child: ListView.builder(
            padding: const EdgeInsetsDirectional.only(start: 20, end: 10),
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
                        SizedBox(height: titleH, child: Text(movie.title,
                            textDirection: directionOf(movie.title),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: Theme.of(context)
                                .textTheme
                                .labelMedium)),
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
