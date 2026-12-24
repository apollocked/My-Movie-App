import 'package:flutter/material.dart';
import 'package:my_movie/common/widgets/pop_icon.dart';

/// One quiet icon-over-label action under the trailer button.
class DetailAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color? color;

  /// Null while it is still loading.
  final bool? active;
  final VoidCallback onTap;

  const DetailAction(
      {super.key,
      required this.icon,
      required this.label,
      required this.onTap,
      required this.active,
      this.color});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      button: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              PopIcon(icon,
                  active: active,
                  color: color ?? theme.colorScheme.onSurface,
                  size: 26),
              const SizedBox(height: 6),
              Text(label,
                  maxLines: 2,
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall
                      ?.copyWith(color: theme.hintColor)),
            ],
          ),
        ),
      ),
    );
  }
}
