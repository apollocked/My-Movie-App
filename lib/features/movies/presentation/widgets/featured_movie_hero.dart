import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:my_movie/core/di/injection.dart';
import 'package:my_movie/core/localization/translations.dart';
import 'package:my_movie/core/theme/app_colors.dart';
import 'package:my_movie/core/utils/responsive.dart';
import 'package:my_movie/features/movies/data/services/collection_service.dart';
import 'package:my_movie/features/movies/domain/entities/movie.dart';
import 'hero/hero_gradient_overlay.dart';
import 'release_countdown_badge.dart';

class FeaturedMovieHero extends StatelessWidget {
  final Movie? movie;
  final VoidCallback? onPlayPressed, onInfoPressed;

  const FeaturedMovieHero(
      {super.key, required this.movie, this.onPlayPressed, this.onInfoPressed});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (movie == null) {
      return Container(
          color: theme.cardColor,
          child: const Center(child: CircularProgressIndicator()));
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        Hero(
          tag: 'featured_poster_${movie!.id}',
          child: CachedNetworkImage(
            imageUrl: movie!.fullPosterUrl,
            fit: BoxFit.cover,
            alignment: Alignment.topCenter,
            placeholder: (_, __) => Container(color: theme.cardColor),
            errorWidget: (_, __, ___) => Container(color: theme.cardColor),
          ),
        ),
        const HeroGradientOverlay(),
        _buildContent(context, theme),
      ],
    );
  }

  Widget _buildContent(BuildContext context, ThemeData theme) {
    final m = movie!;
    final year = m.releaseDate.split('-').first;
    final side = AppSizing.safeHorizontal(context);
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Padding(
        // Bottom room is for the slider's progress bars.
        padding: EdgeInsets.fromLTRB(side, 0, side, 44),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.star_rounded,
                    color: AppColors.ratingGold, size: 18),
                const SizedBox(width: 4),
                Text(
                  [m.voteAverage.toStringAsFixed(1), if (year.isNotEmpty) year]
                      .join('  ·  '),
                  style: theme.textTheme.labelLarge?.copyWith(
                      color: Colors.white70, fontWeight: FontWeight.w600),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(m.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.displayMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    height: 1.05)),
            if (ReleaseCountdownBadge.isUpcoming(m)) ...[
              const SizedBox(height: 10),
              ReleaseCountdownBadge(movie: m),
            ],
            const SizedBox(height: 18),
            Row(
              children: [
                FilledButton.icon(
                  onPressed: onPlayPressed,
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: Text(t.cinema.trailer),
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.black,
                    minimumSize: const Size(0, 48),
                    padding: const EdgeInsets.symmetric(horizontal: 22),
                    textStyle: theme.textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
                const SizedBox(width: 10),
                _WatchLaterButton(movie: m),
                const SizedBox(width: 10),
                _GlassIconButton(
                  icon: Icons.info_outline_rounded,
                  tooltip: t.cinema.details,
                  onPressed: onInfoPressed,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _GlassIconButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  const _GlassIconButton(
      {required this.icon, required this.tooltip, this.onPressed});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      tooltip: tooltip,
      icon: Icon(icon),
      style: IconButton.styleFrom(
        fixedSize: const Size(48, 48),
        foregroundColor: Colors.white,
        backgroundColor: Colors.white.withValues(alpha: 0.16),
        side: BorderSide(color: Colors.white.withValues(alpha: 0.24)),
      ),
    );
  }
}

class _WatchLaterButton extends StatefulWidget {
  final Movie movie;
  const _WatchLaterButton({required this.movie});

  @override
  State<_WatchLaterButton> createState() => _WatchLaterButtonState();
}

class _WatchLaterButtonState extends State<_WatchLaterButton> {
  final _service = getIt<CollectionService>();
  late final Stream<bool> _stream =
      _service.isInCollectionStream('watch_later', widget.movie.id);

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<bool>(
      stream: _stream,
      initialData: false,
      builder: (context, snapshot) {
        final saved = snapshot.data ?? false;
        return _GlassIconButton(
          icon: saved ? Icons.bookmark_rounded : Icons.bookmark_add_outlined,
          tooltip:
              saved ? t.cinema.remove_watch_later : t.cinema.add_watch_later,
          onPressed: () =>
              _service.toggleCollection(widget.movie, 'watch_later'),
        );
      },
    );
  }
}
