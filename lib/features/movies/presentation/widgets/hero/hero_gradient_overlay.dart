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
              Color(0x99000000),
              Colors.transparent,
              Colors.transparent,
              Color(0xB007090F),
              Color(0xFF07090F),
            ],
            stops: [0.0, 0.22, 0.4, 0.75, 1.0]),
      ),
    );
  }
}
