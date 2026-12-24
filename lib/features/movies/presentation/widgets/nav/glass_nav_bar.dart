import 'package:flutter/material.dart';
import 'package:my_movie/core/utils/responsive.dart';
import 'package:my_movie/features/movies/presentation/widgets/watch_later_builder.dart';
import 'nav_item_data.dart';
import 'showcase_nav_item.dart';

class GlassNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onItemTapped;
  final List<GlobalKey> showcaseKeys;

  const GlassNavBar({
    super.key,
    required this.currentIndex,
    required this.onItemTapped,
    this.showcaseKeys = const [],
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Align(
      alignment: Alignment.bottomCenter,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
            AppSizing.wp(context, 5).clamp(20, 40),
            0,
            AppSizing.wp(context, 5).clamp(20, 40),
            AppSizing.hp(context, 1).clamp(16, 32)),
        child: SizedBox(
          height: 70,
          // The bar's height is fixed, so its labels and badge stop growing early.
          child: MediaQuery.withClampedTextScaling(
            maxScaleFactor: 1.1,
            child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.bottomCenter,
            children: [
              _buildGlassBackground(context),
              _buildNavItemsRow(theme),
            ],
          ),
          ),
        ),
      ),
    );
  }

  Widget _buildGlassBackground(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    // Solid tint instead of BackdropFilter: a live blur re-renders the
    // scrolling content behind the bar on every frame.
    return Positioned.fill(
      child: Container(
        decoration: BoxDecoration(
          color: scheme.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(40),
          // Lifts the bar off cards of the same colour scrolling behind it.
          border: Border.all(color: scheme.outline),
          boxShadow: const [
            BoxShadow(
                color: Color(0x29000000), blurRadius: 20, offset: Offset(0, 6)),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItemsRow(ThemeData theme) {
    final inactiveColor = theme.colorScheme.onSurfaceVariant;
    // Cinema design: the active tab is white (ink in light mode); brand red is kept for accents.
    final activeColor = theme.colorScheme.onSurface;

    return Positioned.fill(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        child: WatchLaterBuilder(
          builder: (context, saved) => Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: List.generate(NavItemData.count, (index) {
              return ShowcaseNavItem(
                index: index,
                currentIndex: currentIndex,
                item: NavItemData.forIndex(index),
                activeColor: activeColor,
                inactiveColor: inactiveColor,
                showcaseKey:
                    index < showcaseKeys.length ? showcaseKeys[index] : null,
                onTap: onItemTapped,
                badgeCount: index == NavItemData.library ? saved.length : 0,
              );
            }),
          ),
        ),
      ),
    );
  }
}
