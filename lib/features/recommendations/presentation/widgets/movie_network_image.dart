import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';

class MovieNetworkImage extends StatelessWidget {
  final String backdropUrl;
  final String posterUrl;
  final String title;

  const MovieNetworkImage({
    super.key,
    required this.backdropUrl,
    required this.posterUrl,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final fallback = Container(
      color: theme.colorScheme.surfaceContainer,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.movie_outlined, size: 48,
                color: theme.hintColor),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(title, textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(color: theme.hintColor)),
            ),
          ],
        ),
      ),
    );

    return CachedNetworkImage(
      imageUrl: posterUrl,
      fit: BoxFit.cover,
      placeholder: (_, __) => ColoredBox(color: theme.colorScheme.surfaceContainer),
      errorWidget: (_, __, ___) => CachedNetworkImage(
        imageUrl: backdropUrl,
        fit: BoxFit.cover,
        placeholder: (_, __) => ColoredBox(color: theme.colorScheme.surfaceContainer),
        errorWidget: (_, __, ___) => fallback,
      ),
    );
  }
}
