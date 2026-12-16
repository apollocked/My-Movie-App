import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class MovieShimmerList extends StatelessWidget {
  final double cardHeight;
  const MovieShimmerList({super.key, this.cardHeight = 260});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final baseColor = colors.surfaceContainer;

    return Shimmer.fromColors(
      baseColor: baseColor,
      highlightColor: colors.surfaceContainerHigh,
      child: SizedBox(
        height: cardHeight,
        child: ListView.builder(
          padding: const EdgeInsetsDirectional.only(start: 20.0),
          scrollDirection: Axis.horizontal,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: 4,
          itemBuilder: (context, index) {
            return Container(
              width: cardHeight * 0.68,
              margin: const EdgeInsetsDirectional.only(end: 12, bottom: 8),
              decoration: BoxDecoration(
                color: baseColor,
                borderRadius: BorderRadius.circular(14),
              ),
            );
          },
        ),
      ),
    );
  }
}
