import 'package:flutter/material.dart';
import 'package:my_movie/core/localization/translations.dart';
import 'package:my_movie/features/movies/domain/entities/movie.dart';
import '../movie_network_image.dart';
import 'swipe_card_info_panel.dart';


class MovieSwipeCard extends StatefulWidget {
  final Movie movie;
  final String? fullOverview;
  final VoidCallback? onSwipeLeft;
  final VoidCallback? onSwipeRight;
  final VoidCallback? onTap;

  const MovieSwipeCard({super.key, required this.movie, this.fullOverview, this.onSwipeLeft, this.onSwipeRight, this.onTap});

  @override
  State<MovieSwipeCard> createState() => _MovieSwipeCardState();
}

class _MovieSwipeCardState extends State<MovieSwipeCard> with SingleTickerProviderStateMixin {
  Offset _drag = Offset.zero, _from = Offset.zero, _to = Offset.zero;
  VoidCallback? _onArrive;
  late final AnimationController _snapCtrl;

  static const _threshold = 120.0;

  @override
  void initState() {
    super.initState();
    _snapCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 220))
      ..addListener(() => setState(() =>
          _drag = Offset.lerp(_from, _to, Curves.easeOut.transform(_snapCtrl.value))!))
      ..addStatusListener((s) {
        if (s != AnimationStatus.completed) return;
        final done = _onArrive;
        _onArrive = null;
        done?.call();
      });
  }

  void _animateTo(Offset target, [VoidCallback? onArrive]) {
    _from = _drag;
    _to = target;
    _onArrive = onArrive;
    _snapCtrl.forward(from: 0);
  }

  void _onPanUpdate(DragUpdateDetails d) {
    if (_snapCtrl.isAnimating) return;
    setState(() => _drag += d.delta);
  }

  void _onPanEnd(DragEndDetails _) {
    if (_snapCtrl.isAnimating) return;
    if (_drag.dx.abs() <= _threshold) return _animateTo(Offset.zero);
    final right = _drag.dx > 0;
    final width = MediaQuery.sizeOf(context).width;
    // Fly off first; the parent then swaps in the next title.
    _animateTo(Offset(right ? width * 1.3 : -width * 1.3, _drag.dy), () {
      right ? widget.onSwipeRight?.call() : widget.onSwipeLeft?.call();
    });
  }

  @override
  void dispose() {
    _snapCtrl.dispose();
    super.dispose();
  }

  bool get _isDragging => _drag != Offset.zero;
  double get _rotation => _isDragging ? _drag.dx / 900 : 0;
  double get _dragRatio => _isDragging ? (_drag.dx / _threshold).clamp(-1.0, 1.0) : 0.0;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: widget.movie.title,
      child: GestureDetector(
        onTap: widget.onTap,
        onPanUpdate: _onPanUpdate,
        onPanEnd: _onPanEnd,
        child: Transform.translate(
          offset: _drag,
          child: Transform.rotate(angle: _rotation, child: _card()),
        ),
      ),
    );
  }

  Widget _card() {
    return ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: Stack(
          children: [
            Positioned.fill(
              child: MovieNetworkImage(
                backdropUrl: widget.movie.fullBackdropUrl,
                posterUrl: widget.movie.fullPosterUrl,
                title: widget.movie.title,
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: SwipeCardInfoPanel(movie: widget.movie, fullOverview: widget.fullOverview),
            ),
            if (_isDragging && _dragRatio.abs() > 0.3)
              Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    color: Colors.black54,
                  ),
                  child: Text(
                    _dragRatio > 0 ? t.swipe.save_label : t.swipe.skip_label,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
          ],
        ),
    );
  }
}
