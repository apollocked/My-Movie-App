import 'package:flutter/material.dart';
import 'package:my_movie/features/movies/domain/entities/movie.dart';
import '../movie_network_image.dart';
import 'movie_swipe_card.dart';

class SwipeCardStack extends StatefulWidget {
  final Movie movie;
  /// Shown behind the current card, so the deck reads as a deck.
  final Movie? next;
  final String? fullOverview;
  final VoidCallback? onSwipeLeft;
  final VoidCallback? onSwipeRight;
  final VoidCallback? onTap;

  const SwipeCardStack({super.key, required this.movie, this.next, this.fullOverview, this.onSwipeLeft, this.onSwipeRight, this.onTap});

  @override
  State<SwipeCardStack> createState() => _SwipeCardStackState();
}

class _SwipeCardStackState extends State<SwipeCardStack> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 200));
    _scaleAnim = Tween(begin: 0.94, end: 1.0).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
    _ctrl.value = 1.0;
  }

  @override
  void didUpdateWidget(SwipeCardStack old) {
    super.didUpdateWidget(old);
    if (old.movie.id != widget.movie.id) {
      _ctrl.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final next = widget.next;
    return Stack(
      fit: StackFit.expand,
      children: [
        if (next != null)
          ExcludeSemantics(
            child: Transform.scale(
              scale: 0.94,
              alignment: Alignment.bottomCenter,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(28),
                child: MovieNetworkImage(
                  key: ValueKey(next.id),
                  backdropUrl: next.fullBackdropUrl,
                  posterUrl: next.fullPosterUrl,
                  title: next.title,
                ),
              ),
            ),
          ),
        ScaleTransition(
          scale: _scaleAnim,
          child: Padding(
            // Leaves a strip so the next card peeks out underneath.
            padding: const EdgeInsets.only(bottom: 12),
            child: MovieSwipeCard(
            key: ValueKey(widget.movie.id),
            movie: widget.movie,
            fullOverview: widget.fullOverview,
            onSwipeLeft: widget.onSwipeLeft,
            onSwipeRight: widget.onSwipeRight,
            onTap: widget.onTap,
            ),
          ),
        ),
      ],
    );
  }
}
