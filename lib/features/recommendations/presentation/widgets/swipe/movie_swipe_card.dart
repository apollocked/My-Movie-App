import 'package:flutter/material.dart';
import 'package:my_movie/core/localization/translations.dart';
import 'package:my_movie/core/theme/app_colors.dart';
import 'package:my_movie/features/movies/domain/entities/movie.dart';
import '../movie_network_image.dart';
import 'swipe_card_info_panel.dart';

/// How far a card is dragged towards a decision: -1 skips it, 1 saves it.
double swipeRatio(Offset drag) => (drag.dx / 120).clamp(-1.0, 1.0);

class MovieSwipeCard extends StatelessWidget {
  final Movie movie;
  final String? fullOverview;

  const MovieSwipeCard({super.key, required this.movie, this.fullOverview});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: Stack(
        children: [
          Positioned.fill(
            child: MovieNetworkImage(
              backdropUrl: movie.fullBackdropUrl,
              posterUrl: movie.fullPosterUrl,
              title: movie.title,
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: SwipeCardInfoPanel(movie: movie, fullOverview: fullOverview),
          ),
        ],
      ),
    );
  }
}

/// SAVE or SKIP over the card: grows with the drag, and takes its colour once
/// letting go would decide.
class SwipeLabel extends StatelessWidget {
  final ValueNotifier<Offset> drag;
  const SwipeLabel({super.key, required this.drag});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: drag,
      builder: (context, offset, _) {
        final ratio = swipeRatio(offset);
        if (ratio == 0) return const SizedBox.shrink();
        final saving = ratio > 0;
        final color = ratio.abs() < 1
            ? Colors.black54
            : saving
                ? AppColors.saveGreen
                : AppColors.actionRed;
        return Center(
          child: Opacity(
            opacity: ratio.abs(),
            child: Transform.scale(
              scale: 0.75 + 0.25 * ratio.abs(),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  color: color,
                ),
                // The Kurdish word outgrows the card at large text sizes.
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                          saving
                              ? Icons.bookmark_add_outlined
                              : Icons.close_rounded,
                          color: Colors.white,
                          size: 30),
                      const SizedBox(width: 8),
                      Text(
                        saving ? t.swipe.save_label : t.swipe.skip_label,
                        style: Theme.of(context)
                            .textTheme
                            .headlineMedium
                            ?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
