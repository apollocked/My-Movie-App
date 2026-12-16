import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:my_movie/core/utils/responsive.dart';

class EpisodeHero extends StatelessWidget {
  final String stillPath;

  const EpisodeHero({super.key, required this.stillPath});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SliverAppBar(
      expandedHeight: AppSizing.hp(context, 28).clamp(200, 350),
      pinned: true,
      backgroundColor: theme.scaffoldBackgroundColor,
      leading: Padding(
        padding: const EdgeInsets.all(4),
        child: BackButton(
          style: IconButton.styleFrom(
              backgroundColor: Colors.black54, foregroundColor: Colors.white),
        ),
      ),
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          fit: StackFit.expand,
          children: [
            if (stillPath.isNotEmpty)
              CachedNetworkImage(
                imageUrl: 'https://image.tmdb.org/t/p/w780$stillPath',
                fit: BoxFit.cover,
                placeholder: (_, __) => Container(
                  color: theme.colorScheme.surfaceContainer,
                ),
                errorWidget: (_, __, ___) => Container(
                  color: theme.colorScheme.surfaceContainer,
                  child: Icon(Icons.tv_rounded,
                      size: 48, color: theme.hintColor),
                ),
              )
            else
              Container(
                color: theme.colorScheme.surfaceContainer,
                child: Icon(Icons.tv_rounded,
                    size: 64, color: theme.hintColor),
              ),
            IgnorePointer(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      theme.scaffoldBackgroundColor.withValues(alpha: 0.7),
                      theme.scaffoldBackgroundColor,
                    ],
                    stops: const [0.0, 0.5, 1.0],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
