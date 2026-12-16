import 'package:flutter/material.dart';
import 'package:my_movie/core/localization/translations.dart';

class ForgotPasswordHeader extends StatelessWidget {
  const ForgotPasswordHeader({super.key});
  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Center(child: Image.asset('assets/icon.png', height: 85)),
        SizedBox(height: 24),
        Padding(
          padding: const EdgeInsetsDirectional.only(start: 4),
          child: Text(t.auth.reset_subtitle,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).hintColor)),
        ),
      ],
    );
  }
}
