import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:my_movie/core/localization/translations.dart';
import 'package:my_movie/core/utils/responsive.dart';
import 'package:my_movie/features/movies/presentation/widgets/home/content_toggle.dart';
import 'package:my_movie/features/movies/presentation/widgets/search/category_data.dart';
import 'package:my_movie/features/shows/presentation/cubit/content_type_cubit.dart';

/// Every category, right on the Explore page.
class CategoryBrowser extends StatelessWidget {
  const CategoryBrowser({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isMovies = context.watch<ContentTypeCubit>().state != ContentType.shows;

    final movieCats = [
      CategoryData(t.swipe.sort_options.highest_rated, '/movie/top_rated',
          Icons.star_rounded),
      CategoryData(t.home.now_playing, '/movie/now_playing',
          Icons.play_circle_outline_rounded),
      CategoryData(t.home.popular, '/movie/popular', Icons.whatshot_rounded),
      CategoryData(t.home.upcoming, '/movie/upcoming',
          Icons.calendar_month_rounded),
      CategoryData(t.genres.g_28, '/discover/movie?with_genres=28',
          Icons.flash_on_rounded),
      CategoryData(t.genres.g_878, '/discover/movie?with_genres=878',
          Icons.rocket_launch_rounded),
      CategoryData(t.genres.g_27, '/discover/movie?with_genres=27',
          Icons.nights_stay_rounded),
      CategoryData(t.genres.g_18, '/discover/movie?with_genres=18',
          Icons.theater_comedy_rounded),
      CategoryData(t.genres.g_35, '/discover/movie?with_genres=35',
          Icons.sentiment_satisfied_rounded),
      CategoryData(t.genres.g_10749, '/discover/movie?with_genres=10749',
          Icons.favorite_rounded),
      CategoryData(t.genres.g_53, '/discover/movie?with_genres=53',
          Icons.visibility_rounded),
      CategoryData(t.genres.g_16, '/discover/movie?with_genres=16',
          Icons.animation_rounded),
      CategoryData(t.genres.g_9648, '/discover/movie?with_genres=9648',
          Icons.fingerprint_rounded),
    ];

    final tvCats = [
      CategoryData(t.tv.popular, '/tv/popular', Icons.whatshot_rounded),
      CategoryData(t.swipe.sort_options.highest_rated, '/tv/top_rated',
          Icons.star_rounded),
      CategoryData(t.tv.airing_today, '/tv/airing_today', Icons.today_rounded),
      CategoryData(t.tv.on_the_air, '/tv/on_the_air', Icons.live_tv_rounded),
      CategoryData(t.genres_tv.g_10759, '/discover/tv?with_genres=10759',
          Icons.flash_on_rounded),
      CategoryData(t.genres.g_35, '/discover/tv?with_genres=35',
          Icons.sentiment_satisfied_rounded),
      CategoryData(t.genres.g_18, '/discover/tv?with_genres=18',
          Icons.theater_comedy_rounded),
      CategoryData(t.genres_tv.g_10765, '/discover/tv?with_genres=10765',
          Icons.rocket_launch_rounded),
    ];

    final items = isMovies ? movieCats : tvCats;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(t.search.browse_all,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleLarge
                        ?.copyWith(fontWeight: FontWeight.w800)),
              ),
              const ContentToggle(showAll: false),
            ],
          ),
          const SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.zero,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: AppSizing.gridColumns(context).toInt(),
              mainAxisExtent: 64,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
            ),
            itemCount: items.length,
            itemBuilder: (_, i) => _CategoryTile(items[i]),
          ),
        ],
      ),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  final CategoryData category;
  const _CategoryTile(this.category);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: theme.colorScheme.surfaceContainer,
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push(
            '/see-all/${Uri.encodeComponent(category.endpoint)}',
            extra: category.title),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Row(
            children: [
              Icon(category.icon, size: 22, color: theme.colorScheme.onSurface),
              const SizedBox(width: 12),
              Expanded(
                child: Text(category.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.onSurface,
                        fontWeight: FontWeight.w700,
                        height: 1.25)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
