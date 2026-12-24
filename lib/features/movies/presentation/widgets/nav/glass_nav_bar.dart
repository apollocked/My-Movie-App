import 'package:flutter/material.dart';
import 'package:my_movie/core/utils/reduce_motion.dart';
import 'package:my_movie/core/utils/responsive.dart';
import 'package:my_movie/features/movies/presentation/widgets/watch_later_builder.dart';
import 'nav_item_data.dart';
import 'nav_standard_item.dart';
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
              _buildNavItemsRow(context, theme),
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

  Widget _buildNavItemsRow(BuildContext context, ThemeData theme) {
    final inactiveColor = theme.colorScheme.onSurfaceVariant;
    final activeColor = theme.colorScheme.tertiary;

    return Positioned.fill(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        child: Stack(
          children: [
            _buildHighlight(context, activeColor),
            WatchLaterBuilder(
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
                    showcaseKey: index < showcaseKeys.length
                        ? showcaseKeys[index]
                        : null,
                    onTap: onItemTapped,
                    badgeCount:
                        index == NavItemData.library ? saved.length : 0,
                  );
                }),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// One pill that glides to the active tab.
  Widget _buildHighlight(BuildContext context, Color color) {
    const last = NavItemData.count - 1;
    return AnimatedAlign(
      duration: reduceMotion(context)
          ? Duration.zero
          : const Duration(milliseconds: 380),
      curve: const Cubic(0.3, 1.25, 0.4, 1),
      alignment: AlignmentDirectional(2 * currentIndex / last - 1, 0),
      child: FractionallySizedBox(
        widthFactor: 1 / NavItemData.count,
        // Laid out like a tab, so the pill sits right behind the icon.
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 48,
              height: 36,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(18),
              ),
            ),
            SizedBox(height: NavStandardItem.labelHeight(context)),
          ],
        ),
      ),
    );
  }
}
