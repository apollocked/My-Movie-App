import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:my_movie/core/utils/reduce_motion.dart';
import 'package:my_movie/features/movies/domain/entities/movie.dart';
import 'movie_swipe_card.dart';

/// The deck: the top card follows the finger or is thrown by [fling], while the
/// next one grows into its place underneath.
class SwipeCardStack extends StatefulWidget {
  final Movie movie;
  /// Shown behind the current card, so the deck reads as a deck.
  final Movie? next;

  /// Place of [movie] in the deck. Going back means the last swipe was undone.
  final int index;
  final String? fullOverview;
  final VoidCallback onSwipeLeft;
  final VoidCallback onSwipeRight;
  final VoidCallback onTap;

  const SwipeCardStack({super.key, required this.movie, this.next, required this.index, this.fullOverview, required this.onSwipeLeft, required this.onSwipeRight, required this.onTap});

  @override
  State<SwipeCardStack> createState() => SwipeCardStackState();
}

class SwipeCardStackState extends State<SwipeCardStack> with SingleTickerProviderStateMixin {
  static const _flickSpeed = 700.0;

  // Only the transforms listen to this; the cards are drawn once.
  final _drag = ValueNotifier(Offset.zero);
  late Animatable<Offset> _path;
  late final AnimationController _ctrl = AnimationController(vsync: this)
    ..addListener(() => _drag.value = _path.evaluate(_ctrl));

  /// Thrown off the screen, until the next title arrives.
  bool _away = false;

  /// The side each card left by, so undo brings it back from there.
  final _sides = <int>[];

  double get _offScreen => MediaQuery.sizeOf(context).width * 1.3;
  bool get _armed => swipeRatio(_drag.value).abs() >= 1;

  TickerFuture _glide(Offset to, int ms, Curve curve) {
    _path = Tween(begin: _drag.value, end: to).chain(CurveTween(curve: curve));
    _ctrl.duration = Duration(milliseconds: ms);
    return _ctrl.forward(from: 0);
  }

  /// Throws the card off to [side]: 1 saves it, -1 skips it.
  void fling(int side, {int ms = 340, Curve curve = Curves.easeIn}) {
    if (_away) return;
    _away = true;
    if (!_armed) HapticFeedback.lightImpact();
    void done() {
      _sides.add(side);
      side > 0 ? widget.onSwipeRight() : widget.onSwipeLeft();
    }

    if (reduceMotion(context)) return done();
    _glide(Offset(side * _offScreen, _drag.value.dy), ms, curve)
        .then((_) => done());
  }

  @override
  void didUpdateWidget(SwipeCardStack oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.index == widget.index) return;
    _ctrl.stop();
    _away = false;
    _drag.value = Offset.zero;
    if (widget.index < oldWidget.index && !reduceMotion(context)) {
      final side = _sides.isEmpty ? -1 : _sides.removeLast();
      _drag.value = Offset(side * _offScreen, 0);
      _glide(Offset.zero, 340, Curves.easeOutCubic);
    }
  }

  void _onPanUpdate(DragUpdateDetails d) {
    if (_away) return;
    _ctrl.stop();
    final wasArmed = _armed;
    _drag.value += d.delta;
    if (_armed && !wasArmed) HapticFeedback.lightImpact();
  }

  void _onPanEnd(DragEndDetails d) {
    if (_away) return;
    final dx = _drag.value.dx, speed = d.velocity.pixelsPerSecond.dx;
    final flicked = speed.abs() > _flickSpeed && speed * dx > 0;
    if (_armed || flicked) {
      fling(dx > 0 ? 1 : -1, ms: 220, curve: Curves.easeOut);
    } else {
      _glide(Offset.zero, 220, Curves.easeOut);
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _drag.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final next = widget.next;
    return Semantics(
      button: true,
      label: widget.movie.title,
      child: GestureDetector(
        onTap: widget.onTap,
        onPanUpdate: _onPanUpdate,
        onPanEnd: _onPanEnd,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (next != null) _card(next, widget.index + 1),
            _card(widget.movie, widget.index),
          ],
        ),
      ),
    );
  }

  // Keyed by place, so the card underneath becomes the top one as it is.
  Widget _card(Movie movie, int index) {
    final top = index == widget.index;
    return Padding(
      key: ValueKey(index),
      // Leaves a strip where the next card peeks out underneath.
      padding: const EdgeInsets.only(bottom: 12),
      child: ValueListenableBuilder(
        valueListenable: _drag,
        builder: (_, drag, child) => Transform(
          alignment: top ? Alignment.center : Alignment.bottomCenter,
          transform: top ? _thrown(drag) : _waiting(drag),
          child: child,
        ),
        child: ExcludeSemantics(
          excluding: !top,
          child: Stack(
            fit: StackFit.expand,
            children: [
              RepaintBoundary(
                child: MovieSwipeCard(
                    movie: movie,
                    fullOverview: top ? widget.fullOverview : null),
              ),
              if (top) SwipeLabel(drag: _drag),
            ],
          ),
        ),
      ),
    );
  }

  Matrix4 _thrown(Offset drag) =>
      Matrix4.translationValues(drag.dx, drag.dy, 0)..rotateZ(drag.dx / 900);

  Matrix4 _waiting(Offset drag) {
    final t = swipeRatio(drag).abs();
    final scale = 0.94 + 0.06 * t;
    return Matrix4.diagonal3Values(scale, scale, 1)
      ..setTranslationRaw(0, 12 * (1 - t), 0);
  }
}
