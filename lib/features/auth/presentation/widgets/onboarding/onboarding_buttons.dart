import 'package:flutter/material.dart';
import 'package:my_movie/common/widgets/animated_button.dart';

class OnboardingButtons extends StatelessWidget {
  final VoidCallback? onGetStarted;
  final VoidCallback? onContinueAsGuest;
  final String getStartedText;
  final String continueGuestText;
  final bool isDark;

  const OnboardingButtons({
    super.key,
    this.onGetStarted,
    this.onContinueAsGuest,
    required this.getStartedText,
    required this.continueGuestText,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedButton(
          text: getStartedText,
          onPressed: onGetStarted,
          height: 56,
        ),
        const SizedBox(height: 12),
        AnimatedButton.text(
          text: continueGuestText,
          onPressed: onContinueAsGuest,
          foregroundColor: Theme.of(context).hintColor,
          height: 44,
        ),
      ],
    );
  }
}
