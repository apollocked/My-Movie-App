import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:my_movie/common/widgets/press_scale.dart';
import 'package:my_movie/core/localization/translations.dart';
import 'package:my_movie/core/utils/responsive.dart';
import 'package:my_movie/features/movies/domain/entities/movie.dart';
import 'package:my_movie/features/movies/presentation/widgets/movie_poster_card.dart';

class RecommendationsSection extends StatelessWidget {
  final List<Movie> movies;

  const RecommendationsSection({super.key, required this.movies});

  @override
  Widget build(BuildContext context) {
    if (movies.isEmpty) return const SizedBox.shrink();
    final cardH = AppSizing.hp(context, 22).clamp(170.0, 240.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: _buildSectionHeader(Theme.of(context)),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: cardH,
          child: ListView.builder(
            padding: const EdgeInsetsDirectional.only(start: 20),
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            itemCount: movies.length,
            itemBuilder: (context, index) {
              final movie = movies[index];
              return PressScale(
                child: GestureDetector(
                  onTap: () =>
                      context.push('/${movie.isShow ? 'show' : 'movie'}/${movie.id}', extra: movie),
                  child: MoviePosterCard(height: cardH, movie: movie),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildSectionHeader(ThemeData theme) {
    return Row(
      children: [
        Flexible(child: Text(t.movie_detail.you_might_also_like,
            style: theme.textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w800))),
      ],
    );
  }
}
