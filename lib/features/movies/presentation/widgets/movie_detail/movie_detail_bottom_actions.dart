import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_movie/core/di/injection.dart';
import 'package:my_movie/features/movies/data/services/collection_service.dart';
import 'package:my_movie/core/localization/translations.dart';
import 'package:my_movie/core/theme/app_colors.dart';
import 'package:my_movie/features/movies/domain/entities/movie.dart';
import 'package:my_movie/features/shows/presentation/blocs/show_bloc/show_bloc.dart';
import 'package:my_movie/features/shows/presentation/blocs/show_bloc/show_event.dart';
import '../../blocs/movie_bloc/movie_bloc.dart';
import '../../blocs/movie_bloc/movie_event.dart';
import 'detail_action.dart';
import 'favorite_button.dart';
import 'rating_dialog.dart';
import 'auth_prompt_sheet.dart';
import 'package:my_movie/features/auth/presentation/blocs/auth_bloc.dart';
import 'package:my_movie/features/auth/presentation/blocs/auth_state.dart';

class MovieDetailBottomActions extends StatefulWidget {
  final Movie movie;
  final String? uid;

  const MovieDetailBottomActions({super.key, required this.movie, this.uid});

  @override
  State<MovieDetailBottomActions> createState() => _MovieDetailBottomActionsState();
}

class _MovieDetailBottomActionsState extends State<MovieDetailBottomActions> {
  late final Stream<bool> _watchLaterStream;
  late final Stream<Map<String, dynamic>?> _ratingStream;

  @override
  void initState() {
    super.initState();
    final service = getIt<CollectionService>();
    _watchLaterStream = service.isInCollectionStream('watch_later', widget.movie.id);
    _ratingStream = service.getRatingStream(widget.movie.id);
  }

  void _execAction(BuildContext context, String msg, VoidCallback action) {
    final authState = context.read<AuthBloc>().state;
    if (authState is Authenticated) {
      action();
    } else {
      AuthPromptSheet.show(context, msg);
    }
  }

  void _toggleWatchLater(BuildContext ctx, Movie movie) {
    if (!movie.isShow) {
      ctx.read<MovieBloc>().add(ToggleWatchLater(movie));
    } else {
      ctx.read<ShowBloc>().add(ToggleShowWatchLater(movie));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: StreamBuilder<bool>(
            stream: _watchLaterStream,
            builder: (context, snapshot) {
              final isAdded = snapshot.data ?? false;
              return DetailAction(
                active: snapshot.data,
                label: isAdded
                    ? t.movie_detail.saved
                    : t.movie_detail.watch_later,
                onTap: () => _toggleWatchLater(context, widget.movie),
                icon: isAdded ? Icons.bookmark_rounded : Icons.bookmark_add_outlined,
              );
            },
          ),
        ),
        Expanded(child: FavoriteButton(movie: widget.movie)),
        Expanded(
          child: StreamBuilder<Map<String, dynamic>?>(
            stream: _ratingStream,
            builder: (context, snapshot) {
              final data = snapshot.data;
              final hasRated = data != null;
              final rating = hasRated
                  ? (data['rating'] as num?)?.toDouble()
                  : null;
              return DetailAction(
                // No rating is null as well, so ask whether an answer came.
                active: snapshot.connectionState == ConnectionState.waiting
                    ? null
                    : hasRated,
                color: hasRated ? AppColors.ratingGold : null,
                label: hasRated && rating != null
                    ? '${rating.toInt()}/10'
                    : t.movie_detail.rate_movie,
                onTap: () => _execAction(
                  context,
                  t.movie_detail.actions.rate_movies,
                  () {
                    RatingDialog.show(context, widget.movie, current: rating);
                  },
                ),
                icon: hasRated ? Icons.star_rounded : Icons.star_border_rounded,
              );
            },
          ),
        ),
      ],
    );
  }
}
