import 'package:flutter/material.dart';

class NavStandardItem extends StatelessWidget {
  final bool isSelected;
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final Color activeColor;
  final Color inactiveColor;
  final int index;
  final VoidCallback onTap;
  final int badgeCount;

  const NavStandardItem({
    super.key,
    required this.isSelected,
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.activeColor,
    required this.inactiveColor,
    required this.index,
    required this.onTap,
    this.badgeCount = 0,
  });

  /// The same for every tab: a label that shrinks to fit would otherwise move
  /// its icon off the highlight.
  static double labelHeight(BuildContext context) {
    final style = Theme.of(context).textTheme.labelMedium!;
    return MediaQuery.textScalerOf(context).scale(style.fontSize!) *
        style.height!;
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Expanded(
      child: Semantics(
        button: true,
        selected: isSelected,
        child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(
                height: 36,
                child: Center(
                  child: Badge.count(
                    count: badgeCount,
                    isLabelVisible: badgeCount > 0,
                    // A red badge would melt into the red selected icon.
                    backgroundColor:
                        isSelected ? scheme.onSurface : scheme.primary,
                    textColor: isSelected ? scheme.surface : scheme.onPrimary,
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      transitionBuilder: (child, animation) =>
                          ScaleTransition(scale: animation, child: child),
                      child: Icon(
                        isSelected ? activeIcon : icon,
                        key: ValueKey('${isSelected}_$index'),
                        color: isSelected ? activeColor : inactiveColor,
                        size: isSelected ? 24 : 22,
                      ),
                    ),
                  ),
                ),
              ),
              AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 200),
                  style: (Theme.of(context).textTheme.labelMedium ??
                          const TextStyle())
                      .copyWith(
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    // The brand red is too pale for text this small.
                    color: isSelected ? scheme.onSurface : inactiveColor,
                    letterSpacing: 0.1,
                  ),
                  child: SizedBox(
                    height: labelHeight(context),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.center,
                      child: Text(
                        label,
                        maxLines: 1,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
      ),
    );
  }
}
