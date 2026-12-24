import 'package:flutter/material.dart';
import 'package:my_movie/core/localization/translations.dart';

class ForgotPasswordHeader extends StatelessWidget {
  const ForgotPasswordHeader({super.key});
  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Center(child: Image.asset('assets/logo.png', height: 85)),
        SizedBox(height: 24),
        Text(t.auth.reset_subtitle,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).hintColor)),
      ],
    );
  }
}
