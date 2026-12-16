import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:my_movie/core/di/injection.dart';
import 'package:my_movie/features/movies/data/services/collection_service.dart';
import 'package:my_movie/core/localization/translations.dart';
import 'package:my_movie/core/utils/responsive.dart';
import 'package:my_movie/features/movies/domain/entities/movie.dart';
import 'package:my_movie/features/movies/presentation/widgets/movie_horizontal_list.dart';
import 'package:my_movie/features/shows/presentation/cubit/content_type_cubit.dart';

class WatchLaterRow extends StatefulWidget {
  const WatchLaterRow({super.key});

  @override
  State<WatchLaterRow> createState() => _WatchLaterRowState();
}

class _WatchLaterRowState extends State<WatchLaterRow> {
  final CollectionService _service = getIt<CollectionService>();

  @override
  Widget build(BuildContext context) {
    final isTv = context.watch<ContentTypeCubit>().state == ContentType.shows;

    return StreamBuilder<List<Movie>>(
      stream: _service.watchCollection('watch_later'),
      builder: (context, snapshot) {
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const SizedBox.shrink();
          }
          final allMovies = snapshot.data!;
          final movies = allMovies.where((m) => m.isShow == isTv).toList();
          if (movies.isEmpty) return const SizedBox.shrink();
        return Column(
          children: [
            MovieHorizontalList(
              title: t.movie_detail.watch_later,
              movies: movies,
              cardHeight: AppSizing.hp(context, 22).clamp(170.0, 240.0),
              onMovieTap: (Movie movie) {
                if (isTv) {
                  context.push('/show/${movie.id}', extra: movie);
                } else {
                  context.push('/movie/${movie.id}', extra: movie);
                }
              },
            ),
            const SizedBox(height: 16),
          ],
        );
      },
    );
  }
}
