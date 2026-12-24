import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_movie/core/di/injection.dart';
import 'package:my_movie/features/auth/presentation/blocs/auth_bloc.dart';
import 'package:my_movie/features/auth/presentation/blocs/auth_state.dart';
import 'package:my_movie/features/movies/data/services/collection_service.dart';
import 'package:my_movie/features/movies/domain/entities/movie.dart';

typedef SavedBuilder = Widget Function(BuildContext context, List<Movie> saved);

/// Rebuilds with the Watch Later titles, newest first.
class WatchLaterBuilder extends StatelessWidget {
  final SavedBuilder builder;
  const WatchLaterBuilder({super.key, required this.builder});

  @override
  Widget build(BuildContext context) {
    final signedIn = context.select((AuthBloc b) => b.state is Authenticated);
    // Keyed: signing in or out switches between the account's list and the guest one.
    return _Saved(key: ValueKey(signedIn), builder: builder);
  }
}

class _Saved extends StatefulWidget {
  final SavedBuilder builder;
  const _Saved({super.key, required this.builder});

  @override
  State<_Saved> createState() => _SavedState();
}

class _SavedState extends State<_Saved> {
  final _stream = getIt<CollectionService>().watchCollection('watch_later');

  @override
  Widget build(BuildContext context) => StreamBuilder<List<Movie>>(
        stream: _stream,
        builder: (context, snapshot) =>
            widget.builder(context, snapshot.data ?? const []),
      );
}
