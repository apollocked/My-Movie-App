import 'package:flutter/material.dart';
import 'package:my_movie/core/localization/translations.dart';

class WhatToWatchDialog extends StatelessWidget {
  const WhatToWatchDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(t.what_to_watch_dialog.title),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _StepIndicator(
                number: '1',
                title: t.what_to_watch_dialog.step1_title,
                desc: t.what_to_watch_dialog.step1_desc),
            const SizedBox(height: 16),
            _StepIndicator(
                number: '2',
                title: t.what_to_watch_dialog.step2_title,
                desc: t.what_to_watch_dialog.step2_desc),
            const SizedBox(height: 16),
            _StepIndicator(
                number: '3',
                title: t.what_to_watch_dialog.step3_title,
                desc: t.what_to_watch_dialog.step3_desc),
          ],
        ),
      ),
      actions: [
        FilledButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(t.what_to_watch_dialog.got_it),
        ),
      ],
    );
  }
}

class _StepIndicator extends StatelessWidget {
  final String number;
  final String title;
  final String desc;

  const _StepIndicator(
      {required this.number, required this.title, required this.desc});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(number,
            style: theme.textTheme.titleSmall?.copyWith(
                color: theme.hintColor, fontWeight: FontWeight.w800)),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: Theme.of(context)
                      .textTheme
                      .titleSmall
                      ?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              Text(desc,
                  style: theme.textTheme.bodySmall
                      ?.copyWith(color: theme.hintColor, height: 1.4)),
            ],
          ),
        ),
      ],
    );
  }
}
