import 'package:flutter/material.dart';

class HeroGradientOverlay extends StatelessWidget {
  const HeroGradientOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    // Top scrim keeps the overlay header legible; bottom keeps the title legible.
    return const DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.black54,
              Colors.transparent,
              Colors.transparent,
              Colors.black54,
              Colors.black87,
            ],
            stops: [0.0, 0.22, 0.4, 0.75, 1.0]),
      ),
    );
  }
}
