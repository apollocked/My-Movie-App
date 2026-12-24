import 'package:flutter/material.dart';
import 'package:my_movie/core/utils/reduce_motion.dart';

/// Fades [child] in as it rises into place, once, when it is first built.
class FadeInUp extends StatelessWidget {
  final Widget child;

  /// Place in a staggered group: each step starts 70 ms after the one before.
  final int order;

  const FadeInUp({super.key, required this.child, this.order = 0});

  @override
  Widget build(BuildContext context) {
    if (reduceMotion(context)) return child;
    final delay = 70 * order;
    final total = 360 + delay;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: total),
      curve: Interval(delay / total, 1, curve: Curves.easeOutCubic),
      builder: (_, v, child) => Opacity(
        opacity: v,
        child: Transform.translate(
            offset: Offset(0, 14 * (1 - v)), child: child),
      ),
      // Drawn once, then only moved.
      child: RepaintBoundary(child: child),
    );
  }
}
