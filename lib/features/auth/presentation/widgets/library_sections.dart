import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:my_movie/common/widgets/press_scale.dart';
import 'package:my_movie/core/di/injection.dart';
import 'package:my_movie/core/localization/translations.dart';
import 'package:my_movie/core/utils/responsive.dart';
import 'package:my_movie/features/movies/data/services/collection_service.dart';
import 'package:my_movie/features/movies/domain/entities/movie.dart';
import 'package:my_movie/features/movies/presentation/widgets/empty_state_widget.dart';
import 'package:my_movie/features/movies/presentation/widgets/home/content_toggle.dart';
import 'package:my_movie/features/movies/presentation/widgets/movie_poster_card.dart';
import 'package:my_movie/features/shows/presentation/cubit/content_type_cubit.dart';

/// Watch Later, Favorites and Ratings as tabs over one poster grid.
class LibrarySections extends StatefulWidget {
  /// Guests with nothing saved see only the sign-in pitch.
  final bool showWhenEmpty;
  const LibrarySections({super.key, this.showWhenEmpty = false});

  @override
  State<LibrarySections> createState() => _LibrarySectionsState();
}

class _LibrarySectionsState extends State<LibrarySections> {
  static const _types = ['watch_later', 'favorites', 'ratings'];
  final _items = <int, List<Movie>>{};
  late final List<StreamSubscription<List<Movie>>> _subs;
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    final service = getIt<CollectionService>();
    _subs = [
      for (final (i, type) in _types.indexed)
        service.watchCollection(type).listen((v) {
          if (mounted) setState(() => _items[i] = v);
        }),
    ];
  }

  @override
  void dispose() {
    for (final s in _subs) {
      s.cancel();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final type = context.watch<ContentTypeCubit>().state;
    if (!widget.showWhenEmpty && _items.values.every((v) => v.isEmpty)) {
      return const SizedBox.shrink();
    }
    List<Movie> of(int i) =>
        (_items[i] ?? const []).where(type.includes).toList();
    final labels = [
      t.profile.watch_later,
      t.profile.my_favorites,
      t.profile.my_ratings
    ];
    final movies = of(_tab);
    final (emptyIcon, emptyTitle) = [
      (Icons.bookmark_outline_rounded, t.profile.empty_watch_later),
      (Icons.favorite_border_rounded, t.profile.empty_favorites),
      (Icons.star_outline_rounded, t.profile.empty_ratings),
    ][_tab];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const ContentToggle(),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          clipBehavior: Clip.none,
          child: Row(
            children: [
              for (final (i, label) in labels.indexed)
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 8),
                  child: ChoiceChip(
                    label: Text('$label  ${of(i).length}'),
                    selected: i == _tab,
                    showCheckmark: false,
                    onSelected: (_) => setState(() => _tab = i),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (movies.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: EmptyStateWidget(icon: emptyIcon, title: emptyTitle),
          )
        else
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.zero,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: AppSizing.gridColumns(context,
                      mobile: 3, tablet: 4, desktop: 6)
                  .toInt(),
              childAspectRatio: 0.67,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
            ),
            itemCount: movies.length,
            itemBuilder: (context, i) {
              final m = movies[i];
              return PressScale(
                // Keyed: the poster's rating badge follows its own title.
                key: ValueKey('library_${_tab}_${m.id}'),
                child: GestureDetector(
                  onTap: () => context.push(
                      '/${m.isShow ? 'show' : 'movie'}/${m.id}',
                      extra: m),
                  child: MoviePosterCard(movie: m, fillWidth: true),
                ),
              );
            },
          ),
        const SizedBox(height: 24),
      ],
    );
  }
}
