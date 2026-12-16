import 'package:flutter/material.dart';
import 'package:my_movie/core/localization/translations.dart';

class ErrorSwipeView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const ErrorSwipeView({super.key, required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline_rounded, size: 56,
                color: Theme.of(context).colorScheme.onSurfaceVariant),
            const SizedBox(height: 24),
            Text(t.swipe.error_title, textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).hintColor)),
            const SizedBox(height: 24),
            FilledButton(onPressed: onRetry, child: Text(t.swipe.retry)),
          ],
        ),
      ),
    );
  }
}

class EmptySwipeView extends StatelessWidget {
  final String message;
  final VoidCallback onChangeFilters;

  const EmptySwipeView({super.key, required this.message, required this.onChangeFilters});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.sentiment_dissatisfied_rounded, size: 56,
                color: Theme.of(context).colorScheme.onSurfaceVariant),
            const SizedBox(height: 24),
            Text(message, textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 24),
            FilledButton(onPressed: onChangeFilters, child: Text(t.swipe.change_filters)),
          ],
        ),
      ),
    );
  }
}

class AllSwipedView extends StatelessWidget {
  final int count;
  final VoidCallback onViewWatchLater;
  final VoidCallback onRefine;

  const AllSwipedView({
    super.key,
    required this.count,
    required this.onViewWatchLater,
    required this.onRefine,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.check_circle_outline_rounded, size: 56,
                color: theme.colorScheme.onSurfaceVariant),
            const SizedBox(height: 24),
            Text(t.swipe.all_caught_up, textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 12),
            Text(count == 0 ? t.swipe.no_movies_added
                : '$count ${count == 1 ? t.swipe.movie_added : t.swipe.movies_added}',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(color: theme.hintColor)),
            const SizedBox(height: 24),
            FilledButton(onPressed: onRefine, child: Text(t.swipe.change_filters)),
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: onViewWatchLater,
              icon: const Icon(Icons.bookmark_outline_rounded),
              label: Text(t.swipe.view_watch_later),
            ),
          ],
        ),
      ),
    );
  }
}
