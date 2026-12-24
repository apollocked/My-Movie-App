import 'package:flutter/material.dart';
import 'package:my_movie/core/localization/translations.dart';
import 'package:showcaseview/showcaseview.dart';
import 'nav_item_data.dart';
import 'nav_standard_item.dart';

class ShowcaseNavItem extends StatelessWidget {
  final int index;
  final int currentIndex;
  final NavItemData item;
  final Color activeColor;
  final Color inactiveColor;
  final GlobalKey? showcaseKey;
  final ValueChanged<int> onTap;
  final int badgeCount;

  const ShowcaseNavItem({
    super.key,
    required this.index,
    required this.currentIndex,
    required this.item,
    required this.activeColor,
    required this.inactiveColor,
    this.showcaseKey,
    required this.onTap,
    this.badgeCount = 0,
  });

  @override
  Widget build(BuildContext context) {
    final navItem = NavStandardItem(
      isSelected: currentIndex == index,
      icon: item.icon,
      activeIcon: item.activeIcon,
      label: item.label,
      activeColor: activeColor,
      inactiveColor: inactiveColor,
      index: index,
      onTap: () => onTap(index),
      badgeCount: badgeCount,
    );

    if (showcaseKey == null) return navItem;
    final desc = switch (index) {
      0 => t.onboarding.tooltips.browse.desc,
      1 => t.onboarding.tooltips.search.desc,
      2 => t.onboarding.tooltips.recommend.desc,
      _ => t.onboarding.tooltips.profile.desc,
    };
    final scheme = Theme.of(context).colorScheme;
    return Showcase(
      key: showcaseKey!,
      title: item.label,
      description: desc,
      tooltipBackgroundColor: scheme.surface,
      textColor: scheme.onSurface,
      child: navItem,
    );
  }
}
