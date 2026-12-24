import 'package:flutter/material.dart';
import 'package:my_movie/features/movies/domain/entities/movie.dart';
import 'package:my_movie/features/movies/presentation/widgets/home/ambient_glow.dart';

/// Builds with the page background, tinted by [movie]'s poster once known.
class PosterTint extends StatefulWidget {
  final Movie movie;
  final Widget Function(Color background) builder;

  const PosterTint({super.key, required this.movie, required this.builder});

  @override
  State<PosterTint> createState() => _PosterTintState();
}

class _PosterTintState extends State<PosterTint> {
  // Picking the colour can cost a frame, so it waits for the page transition.
  late final _color = Future.delayed(const Duration(milliseconds: 350),
      () => mounted ? posterColor(widget.movie) : null);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return FutureBuilder(
      future: _color,
      builder: (_, snapshot) => widget.builder(Color.alphaBlend(
          glowTint(snapshot.data, theme.brightness),
          theme.scaffoldBackgroundColor)),
    );
  }
}
