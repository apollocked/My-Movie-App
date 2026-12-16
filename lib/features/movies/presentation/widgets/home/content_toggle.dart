import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_movie/core/localization/translations.dart';
import 'package:my_movie/features/shows/presentation/cubit/content_type_cubit.dart';

/// Movies / TV switch that sits on the hero (translucent) or on a plain background.
class ContentToggle extends StatelessWidget {
  final bool solid;
  const ContentToggle({super.key, this.solid = true});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final current = context.watch<ContentTypeCubit>().state;
    final labels = context.t.search.filters;
    final track = solid
        ? theme.colorScheme.onSurface.withValues(alpha: 0.08)
        : Colors.white.withValues(alpha: 0.16);
    final idleText =
        solid ? theme.colorScheme.onSurface.withValues(alpha: 0.7) : Colors.white;
    final activeBg = solid ? theme.colorScheme.primary : Colors.white;
    final activeText = solid ? theme.colorScheme.onPrimary : Colors.black;

    Widget tab(ContentType type, String label) {
      final selected = current == type;
      return Semantics(
        button: true,
        selected: selected,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => context.read<ContentTypeCubit>().select(type),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            constraints: const BoxConstraints(minHeight: 44),
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: selected ? activeBg : Colors.transparent,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Text(label,
                style: theme.textTheme.labelLarge?.copyWith(
                    color: selected ? activeText : idleText,
                    fontWeight: FontWeight.w700)),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
          color: track, borderRadius: BorderRadius.circular(25)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          tab(ContentType.movies, labels.movies),
          tab(ContentType.shows, labels.tv_shows),
        ],
      ),
    );
  }
}
