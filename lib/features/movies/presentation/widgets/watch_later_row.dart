import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:my_movie/core/localization/translations.dart';
import 'package:my_movie/core/utils/responsive.dart';
import 'package:my_movie/features/movies/presentation/widgets/home/row_header.dart';
import 'package:my_movie/features/movies/presentation/widgets/movie_horizontal_list.dart';
import 'package:my_movie/features/movies/presentation/widgets/watch_later_builder.dart';
import 'package:my_movie/features/shows/presentation/cubit/content_type_cubit.dart';

class WatchLaterRow extends StatelessWidget {
  const WatchLaterRow({super.key});

  @override
  Widget build(BuildContext context) {
    final type = context.watch<ContentTypeCubit>().state;

    return WatchLaterBuilder(
      builder: (context, saved) {
        final movies = saved.where(type.includes).toList();
        if (movies.isEmpty) return const SizedBox.shrink();
        return Column(
          children: [
            RowHeader(
              title: t.movie_detail.watch_later,
              // The Library tab opens on Watch Later.
              onSeeAll: () => context.go('/profile'),
            ),
            MovieHorizontalList(
              movies: movies,
              cardHeight: AppSizing.hp(context, 22).clamp(170.0, 240.0),
            ),
            const SizedBox(height: 16),
          ],
        );
      },
    );
  }
}
