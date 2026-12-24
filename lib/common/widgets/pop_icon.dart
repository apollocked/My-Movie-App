import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:my_movie/core/utils/reduce_motion.dart';

/// An icon that springs, with a ring and a light vibration, when it turns on.
class PopIcon extends StatefulWidget {
  final IconData icon;

  /// Null until it is known, so a page that opens on a saved title stays still.
  final bool? active;
  final Color? color;
  final double? size;

  const PopIcon(this.icon,
      {super.key, required this.active, this.color, this.size});

  @override
  State<PopIcon> createState() => _PopIconState();
}

class _PopIconState extends State<PopIcon>
    with SingleTickerProviderStateMixin {
  static final _spring = TweenSequence([
    TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.7), weight: 20),
    TweenSequenceItem(tween: Tween(begin: 0.7, end: 1.3), weight: 30),
    TweenSequenceItem(tween: Tween(begin: 1.3, end: 0.95), weight: 25),
    TweenSequenceItem(tween: Tween(begin: 0.95, end: 1.0), weight: 25),
  ]);

  late final _ctrl = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 440), value: 1);

  @override
  void didUpdateWidget(PopIcon old) {
    super.didUpdateWidget(old);
    if (old.active == null || old.active == widget.active) return;
    // The same title on a page underneath hears the change too.
    if (!TickerMode.valuesOf(context).enabled) return;
    HapticFeedback.lightImpact();
    if (widget.active == true && !reduceMotion(context)) _ctrl.forward(from: 0);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.color ?? IconTheme.of(context).color!;
    return Stack(
      alignment: Alignment.center,
      clipBehavior: Clip.none,
      children: [
        if (widget.active == true)
          Positioned.fill(
            child: FadeTransition(
              opacity: _ctrl.drive(Tween(begin: 0.7, end: 0.0)),
              child: ScaleTransition(
                scale: _ctrl.drive(Tween(begin: 0.6, end: 2.0)),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: color, width: 1.5),
                  ),
                ),
              ),
            ),
          ),
        ScaleTransition(
          scale: _ctrl.drive(_spring),
          child: Icon(widget.icon, color: color, size: widget.size),
        ),
      ],
    );
  }
}
