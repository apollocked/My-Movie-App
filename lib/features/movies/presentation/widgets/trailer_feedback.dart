import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';

class TrailerFallback extends StatelessWidget {
  final String imageUrl;

  const TrailerFallback({super.key, required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    return CachedNetworkImage(
      imageUrl: imageUrl,
      fit: BoxFit.cover,
      placeholder: (_, __) => Container(
        color: Theme.of(context).colorScheme.surfaceContainer,
      ),
      errorWidget: (_, __, ___) => ColoredBox(
        color: Theme.of(context).colorScheme.surfaceContainer,
        child: Center(
          child: Icon(Icons.movie_rounded, color: Theme.of(context).hintColor),
        ),
      ),
    );
  }
}
