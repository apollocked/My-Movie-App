import 'package:flutter/material.dart';
import 'package:my_movie/core/localization/translations.dart';

/// Cancel and confirm side by side at equal width, closing the dialog first.
/// Long words shrink a little: Kurdish ones would otherwise break in two.
class DialogButtons extends StatelessWidget {
  final String confirmText;
  final VoidCallback onConfirm;
  final bool isDestructive;

  const DialogButtons({
    super.key,
    required this.confirmText,
    required this.onConfirm,
    this.isDestructive = false,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    const padding = EdgeInsets.symmetric(horizontal: 8);
    Widget label(String text) =>
        FittedBox(fit: BoxFit.scaleDown, child: Text(text));

    return Row(
      children: [
        Expanded(
          child: TextButton(
            style: TextButton.styleFrom(
                padding: padding, minimumSize: const Size(0, 52)),
            onPressed: () => Navigator.pop(context),
            child: label(t.common.cancel),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: FilledButton(
            style: FilledButton.styleFrom(
              padding: padding,
              backgroundColor: isDestructive ? scheme.error : null,
              foregroundColor: isDestructive ? scheme.onError : null,
            ),
            onPressed: () {
              Navigator.pop(context);
              onConfirm();
            },
            child: label(confirmText),
          ),
        ),
      ],
    );
  }
}
