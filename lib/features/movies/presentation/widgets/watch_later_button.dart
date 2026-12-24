import 'package:flutter/material.dart';
import 'package:my_movie/common/widgets/pop_icon.dart';
import 'package:my_movie/core/di/injection.dart';
import 'package:my_movie/core/localization/translations.dart';
import 'package:my_movie/features/movies/data/services/collection_service.dart';
import 'package:my_movie/features/movies/domain/entities/movie.dart';

class WatchLaterButton extends StatefulWidget {
  final Movie movie;
  final Color foreground, background;

  const WatchLaterButton({
    super.key,
    required this.movie,
    required this.foreground,
    required this.background,
  });

  @override
  State<WatchLaterButton> createState() => _WatchLaterButtonState();
}

class _WatchLaterButtonState extends State<WatchLaterButton> {
  final _service = getIt<CollectionService>();
  late final Stream<bool> _stream =
      _service.isInCollectionStream('watch_later', widget.movie.id);

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<bool>(
      stream: _stream,
      builder: (context, snapshot) {
        final saved = snapshot.data ?? false;
        return IconButton(
          onPressed: () =>
              _service.toggleCollection(widget.movie, 'watch_later'),
          tooltip: saved ? t.cinema.remove_watch_later : t.cinema.add_watch_later,
          icon: PopIcon(
              saved ? Icons.bookmark_rounded : Icons.bookmark_add_outlined,
              active: snapshot.data),
          style: IconButton.styleFrom(
            fixedSize: const Size(48, 48),
            foregroundColor: widget.foreground,
            backgroundColor: widget.background,
          ),
        );
      },
    );
  }
}
