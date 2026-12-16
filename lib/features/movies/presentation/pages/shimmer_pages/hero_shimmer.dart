import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'package:my_movie/core/utils/responsive.dart';

class HeroShimmer extends StatelessWidget {
  const HeroShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final baseColor = theme.colorScheme.surfaceContainer;
    final highlightColor = theme.colorScheme.surfaceContainerHigh;

    return Shimmer.fromColors(
      baseColor: baseColor,
      highlightColor: highlightColor,
      child: Container(
        height: AppSizing.hp(context, 72).clamp(460.0, 680.0),
        width: double.infinity,
        color: baseColor,
        child: Stack(
          children: [
            PositionedDirectional(
              bottom: 44,
              start: AppSizing.safeHorizontal(context),
              end: AppSizing.safeHorizontal(context),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _block(highlightColor, 90, 14),
                  const SizedBox(height: 8),
                  _block(highlightColor, 240, 40),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      _block(highlightColor, 120, 48),
                      const SizedBox(width: 10),
                      _block(highlightColor, 48, 48, circle: true),
                      const SizedBox(width: 10),
                      _block(highlightColor, 48, 48, circle: true),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _block(Color color, double width, double height,
          {bool circle = false}) =>
      Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: color,
          shape: circle ? BoxShape.circle : BoxShape.rectangle,
          borderRadius: circle ? null : BorderRadius.circular(14),
        ),
      );
}
