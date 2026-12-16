import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:my_movie/core/di/injection.dart';
import 'package:my_movie/core/localization/translations.dart';
import 'package:my_movie/features/movies/data/services/collection_service.dart';
import 'package:my_movie/features/movies/domain/entities/movie.dart';

/// Long-press quick actions for a poster: Watch Later and Favorites.
Future<void> showMovieActionsSheet(BuildContext context, Movie movie) {
  HapticFeedback.mediumImpact();
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    showDragHandle: true,
    shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    builder: (sheetContext) {
      final theme = Theme.of(sheetContext);
      final year = movie.releaseDate.split('-').first;
      return SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
              child: Text(
                year.isEmpty ? movie.title : '${movie.title} · $year',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            _CollectionTile(
              movie: movie,
              collection: 'watch_later',
              icon: Icons.bookmark_add_outlined,
              activeIcon: Icons.bookmark_remove_outlined,
              addLabel: t.cinema.add_watch_later,
              removeLabel: t.cinema.remove_watch_later,
            ),
            _CollectionTile(
              movie: movie,
              collection: 'favorites',
              icon: Icons.favorite_border_rounded,
              activeIcon: Icons.heart_broken_outlined,
              addLabel: t.cinema.add_favorite,
              removeLabel: t.cinema.remove_favorite,
            ),
            const SizedBox(height: 8),
          ],
        ),
      );
    },
  );
}

class _CollectionTile extends StatelessWidget {
  final Movie movie;
  final String collection;
  final IconData icon, activeIcon;
  final String addLabel, removeLabel;

  const _CollectionTile({
    required this.movie,
    required this.collection,
    required this.icon,
    required this.activeIcon,
    required this.addLabel,
    required this.removeLabel,
  });

  @override
  Widget build(BuildContext context) {
    final service = getIt<CollectionService>();
    return StreamBuilder<bool>(
      stream: service.isInCollectionStream(collection, movie.id),
      initialData: false,
      builder: (context, snapshot) {
        final active = snapshot.data ?? false;
        return ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 24),
          leading: Icon(active ? activeIcon : icon),
          title: Text(active ? removeLabel : addLabel),
          onTap: () {
            service.toggleCollection(movie, collection);
            Navigator.of(context).pop();
          },
        );
      },
    );
  }
}
