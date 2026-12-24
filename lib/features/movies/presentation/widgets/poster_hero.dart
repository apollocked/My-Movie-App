import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:my_movie/features/movies/domain/entities/movie.dart';

/// The tapped poster grows into the header of its page, and shrinks back.
class PosterHero extends StatelessWidget {
  /// Matched by identity: rows can show the same title twice, so the page
  /// must be opened with the very instance the card holds.
  final Movie movie;
  final Widget child;

  const PosterHero({super.key, required this.movie, required this.child});

  @override
  Widget build(BuildContext context) {
    return HeroMode(
      // Hidden tabs stay mounted and can hold the same instance.
      enabled: TickerMode.valuesOf(context).enabled,
      child: Hero(
        tag: movie,
        // Images only: the page's header may be a video by now.
        flightShuttleBuilder: (_, animation, __, ___, ____) => ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: Stack(
            fit: StackFit.expand,
            children: [
              _image(movie.fullPosterUrl),
              FadeTransition(
                  opacity: animation, child: _image(movie.fullBackdropUrl)),
            ],
          ),
        ),
        child: child,
      ),
    );
  }

  Widget _image(String url) => CachedNetworkImage(
        imageUrl: url,
        fit: BoxFit.cover,
        fadeInDuration: Duration.zero,
        placeholder: (_, __) => const SizedBox.shrink(),
        errorWidget: (_, __, ___) => const SizedBox.shrink(),
      );
}
