import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_movie/core/di/injection.dart';
import 'package:my_movie/core/localization/translations.dart';
import 'package:my_movie/features/movies/data/services/collection_service.dart';
import 'package:my_movie/features/movies/domain/entities/movie.dart';
import 'package:my_movie/features/shows/presentation/cubit/content_type_cubit.dart';
import 'package:my_movie/features/shows/presentation/blocs/show_bloc/show_bloc.dart';
import 'package:my_movie/features/shows/presentation/blocs/show_bloc/show_event.dart';
import '../../blocs/movie_bloc/movie_bloc.dart';
import '../../blocs/movie_bloc/movie_event.dart';
import 'detail_action.dart';

class FavoriteButton extends StatefulWidget {
  final Movie movie;

  const FavoriteButton({super.key, required this.movie});

  @override
  State<FavoriteButton> createState() => _FavoriteButtonState();
}

class _FavoriteButtonState extends State<FavoriteButton> {
  late final Stream<bool> _favStream;

  @override
  void initState() {
    super.initState();
    final service = getIt<CollectionService>();
    _favStream = service.isInCollectionStream('favorites', widget.movie.id);
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<bool>(
      stream: _favStream,
      initialData: false,
      builder: (context, snapshot) {
        final isFav = snapshot.data ?? false;
        return DetailAction(
          icon: isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
          label: t.movie_detail.favorite,
          onTap: () {
              final ct = context.read<ContentTypeCubit>().state;
              if (ct == ContentType.movies) {
                context.read<MovieBloc>().add(ToggleFavorite(widget.movie));
              } else {
                context.read<ShowBloc>().add(ToggleShowFavorite(widget.movie));
              }
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                content: Text(isFav
                    ? t.movie_detail.removed_from_favorites
                    : t.movie_detail.added_to_favorites),
                duration: const Duration(seconds: 1),
                behavior: SnackBarBehavior.floating,
              ));
            },
        );
      },
    );
  }
}
