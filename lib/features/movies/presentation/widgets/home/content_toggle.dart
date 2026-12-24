import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_movie/core/localization/translations.dart';
import 'package:my_movie/features/shows/presentation/cubit/content_type_cubit.dart';

/// All / Movies / TV switch that sits on the hero (translucent) or on a plain background.
class ContentToggle extends StatelessWidget {
  final bool solid;

  /// Off where movies and TV cannot be mixed; Movies then stands in for All.
  final bool showAll;
  const ContentToggle({super.key, this.solid = true, this.showAll = true});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final current = context.watch<ContentTypeCubit>().state;
    final labels = context.t.search.filters;
    final track = solid
        ? theme.colorScheme.onSurface.withValues(alpha: 0.08)
        // Dark, so white labels stay readable over a bright poster.
        : Colors.black.withValues(alpha: 0.35);
    final idleText =
        solid ? theme.colorScheme.onSurface.withValues(alpha: 0.7) : Colors.white;
    final activeBg = solid ? theme.colorScheme.onSurface : Colors.white;
    final activeText = solid ? theme.colorScheme.surface : Colors.black;

    Widget tab(ContentType type, String label) {
      final selected = current == type ||
          (!showAll && type == ContentType.movies && current == ContentType.all);
      return Semantics(
        button: true,
        selected: selected,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => context.read<ContentTypeCubit>().select(type),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
            decoration: BoxDecoration(
              color: selected ? activeBg : Colors.transparent,
              borderRadius: BorderRadius.circular(22),
            ),
            // Factors of 1 hug the label; a bare centre fills any height it is given.
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: Text(label,
                  // Three Kurdish labels outgrow a 360-wide header past this.
                  textScaler: MediaQuery.textScalerOf(context)
                      .clamp(maxScaleFactor: 1.3),
                  style: theme.textTheme.labelMedium?.copyWith(
                      color: selected ? activeText : idleText,
                      fontWeight: FontWeight.w700)),
            ),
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
          if (showAll) tab(ContentType.all, labels.all),
          tab(ContentType.movies, labels.movies),
          tab(ContentType.shows, labels.tv),
        ],
      ),
    );
  }
}
