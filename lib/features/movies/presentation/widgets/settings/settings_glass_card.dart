import 'package:flutter/material.dart';

class SettingsGlassCard extends StatelessWidget {
  final Widget child;

  const SettingsGlassCard({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).colorScheme.surfaceContainer,
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: child,
    );
  }
}
