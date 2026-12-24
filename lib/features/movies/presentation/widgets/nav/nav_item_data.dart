import 'package:flutter/material.dart';
import 'package:my_movie/core/localization/translations.dart';

class NavItemData {
  final IconData icon;
  final IconData activeIcon;
  final String label;

  const NavItemData({
    required this.icon,
    required this.activeIcon,
    required this.label,
  });

  static const count = 4;
  static const library = 3;

  static NavItemData forIndex(int index) {
    return switch (index) {
      0 => NavItemData(
          icon: Icons.home_outlined,
          activeIcon: Icons.home_rounded,
          label: t.cinema.nav_home),
      1 => NavItemData(
          icon: Icons.search_outlined,
          activeIcon: Icons.search_rounded,
          label: t.search.explore),
      2 => NavItemData(
          icon: Icons.style_outlined,
          activeIcon: Icons.style_rounded,
          label: t.cinema.nav_tonight),
      3 => NavItemData(
          icon: Icons.video_library_outlined,
          activeIcon: Icons.video_library_rounded,
          label: t.cinema.nav_library),
      _ => throw ArgumentError('Invalid nav index: $index'),
    };
  }
}
