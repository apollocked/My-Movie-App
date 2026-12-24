import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:my_movie/features/movies/domain/entities/movie.dart';

final _posterColors = <String, Color>{};

/// Main colour of a poster, or null when it cannot be loaded.
Future<Color?> posterColor(Movie movie) async {
  final url = movie.fullPosterUrl;
  final known = _posterColors[url];
  if (known != null) return known;
  try {
    final scheme = await ColorScheme.fromImageProvider(
      // Tiny, so picking the colour does not stall the slide animation.
      provider: ResizeImage(CachedNetworkImageProvider(url), width: 24),
      brightness: Brightness.dark,
      dynamicSchemeVariant: DynamicSchemeVariant.vibrant,
    );
    return _posterColors[url] = scheme.primaryContainer;
  } catch (e) {
    debugPrint('posterColor error: $e');
    return null;
  }
}

/// How strongly [color] tints the page.
Color glowTint(Color? color, Brightness brightness) => color == null
    ? Colors.transparent
    : color.withValues(alpha: brightness == Brightness.dark ? 0.55 : 0.18);

/// Soft light behind Home in the colour of the featured poster.
class AmbientGlow extends StatelessWidget {
  final Color? color;
  const AmbientGlow({super.key, required this.color});

  @override
  Widget build(BuildContext context) {
    final tint = glowTint(color, Theme.of(context).brightness);
    return RepaintBoundary(
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 900),
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.topCenter,
            radius: 1.3,
            colors: [tint, tint.withValues(alpha: 0)],
          ),
        ),
      ),
    );
  }
}
