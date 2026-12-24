import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_movie/core/di/injection.dart';
import 'package:my_movie/core/network/api_client.dart';
import 'package:my_movie/core/utils/locale_utils.dart';
import 'package:my_movie/features/movies/domain/entities/movie.dart';
import 'package:my_movie/features/movies/presentation/blocs/settings_cubit/settings_cubit.dart';

/// Columns of trending posters drifting slowly in opposite directions.
/// Stays empty when they cannot be loaded.
class PosterWall extends StatefulWidget {
  const PosterWall({super.key});

  @override
  State<PosterWall> createState() => _PosterWallState();
}

class _PosterWallState extends State<PosterWall>
    with SingleTickerProviderStateMixin {
  static const _columns = 3;
  static const _gap = 10.0;

  late final _drift =
      AnimationController(vsync: this, duration: const Duration(seconds: 70));
  List<String> _posters = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _drift.stop();
    } else if (!_drift.isAnimating) {
      _drift.repeat();
    }
  }

  @override
  void dispose() {
    _drift.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    // The request Home makes for its hero, so Home opens from the cache.
    const endpoint = '/trending/movie/day';
    final locale = context.read<SettingsCubit>().state.locale;
    try {
      final data = await getIt<ApiClient>()
          .get(endpoint, params: {'language': getTmdbLanguageCode(locale)});
      final posters = [
        for (final movie in Movie.listFromTmdb(data, endpoint))
          if (movie.posterPath.isNotEmpty)
            'https://image.tmdb.org/t/p/w342${movie.posterPath}'
      ];
      if (mounted && posters.length >= _columns) {
        setState(() => _posters = posters);
      }
    } catch (e) {
      debugPrint('PosterWall error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: AnimatedOpacity(
        opacity: _posters.isEmpty ? 0 : 1,
        duration: const Duration(milliseconds: 700),
        child: _posters.isEmpty
            ? const SizedBox.expand()
            // Only this layer moves; the text above it is not repainted.
            : RepaintBoundary(
                child: ClipRect(child: LayoutBuilder(builder: _buildColumns)),
              ),
      ),
    );
  }

  Widget _buildColumns(BuildContext context, BoxConstraints box) {
    final width = (box.maxWidth - _gap * (_columns - 1)) / _columns;
    final perColumn = _posters.length ~/ _columns;
    final loop = perColumn * (width * 1.5 + _gap);
    // One spare copy, so the end of a loop looks like its start.
    final copies = (box.maxHeight / loop).ceil() + 1;

    return Row(
      spacing: _gap,
      children: [
        for (var c = 0; c < _columns; c++)
          SizedBox(
            width: width,
            height: box.maxHeight,
            child: OverflowBox(
              alignment: Alignment.topCenter,
              maxHeight: double.infinity,
              child: AnimatedBuilder(
                animation: _drift,
                builder: (_, child) {
                  final step = (_drift.value + c * 0.13) % 1;
                  return Transform.translate(
                    offset: Offset(0, -loop * (c.isOdd ? step : 1 - step)),
                    child: child,
                  );
                },
                child: RepaintBoundary(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (var i = 0; i < perColumn * copies; i++)
                        _poster(_posters[c * perColumn + i % perColumn], width),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _poster(String url, double width) {
    final blank =
        ColoredBox(color: Theme.of(context).colorScheme.surfaceContainer);
    return Padding(
      padding: const EdgeInsets.only(bottom: _gap),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: CachedNetworkImage(
          imageUrl: url,
          width: width,
          height: width * 1.5,
          fit: BoxFit.cover,
          placeholder: (_, __) => blank,
          errorWidget: (_, __, ___) => blank,
        ),
      ),
    );
  }
}
