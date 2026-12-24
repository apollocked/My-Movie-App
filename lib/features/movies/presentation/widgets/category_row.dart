import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:my_movie/core/network/api_client.dart';
import 'package:my_movie/core/utils/locale_utils.dart';
import 'package:my_movie/core/utils/responsive.dart';
import 'package:my_movie/features/movies/domain/entities/movie.dart';
import 'package:my_movie/features/movies/presentation/blocs/settings_cubit/settings_cubit.dart';
import 'package:my_movie/features/movies/presentation/blocs/settings_cubit/settings_state.dart';
import 'package:my_movie/features/movies/presentation/widgets/home/coming_soon_card.dart';
import 'package:my_movie/features/movies/presentation/widgets/home/row_header.dart';
import 'package:my_movie/features/movies/presentation/widgets/movie_horizontal_list.dart';
import 'package:my_movie/features/movies/presentation/pages/shimmer_pages/movie_shimmer_list.dart';

enum RowLayout { posters, top10, comingSoon }

class CategoryRow extends StatefulWidget {
  final ApiClient apiClient;
  final String title;
  final String endpoint;
  final RowLayout layout;

  /// Endpoints of the rows above; titles they lead with move to this row's end.
  final List<String> above;

  const CategoryRow({
    super.key,
    required this.apiClient,
    required this.title,
    required this.endpoint,
    this.layout = RowLayout.posters,
    this.above = const [],
  });

  @override
  State<CategoryRow> createState() => _CategoryRowState();
}

class _CategoryRowState extends State<CategoryRow> {
  List<Movie> _movies = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchMovies(context.read<SettingsCubit>().state.locale);
  }

  Future<void> _fetchMovies(Locale locale) async {
    if (!mounted) return;
    setState(() => _isLoading = true);
    try {
      final movies = await _loadMixed(getTmdbLanguageCode(locale));
      if (widget.layout == RowLayout.comingSoon) {
        movies.removeWhere((m) => m.posterPath.isEmpty && m.backdropPath.isEmpty);
      }

      if (mounted) {
        setState(() {
          _movies = widget.layout == RowLayout.posters
              ? movies
              : movies.take(10).toList();
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('CategoryRow.fetchMovies error: $e');
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<List<Movie>> _load(String endpoint, String language,
          [int page = 1]) async =>
      Movie.listFromTmdb(
          await widget.apiClient.get(endpoint,
              params: {'language': language, if (page > 1) 'page': '$page'}),
          endpoint);

  /// Replays the rows above, so the result does not depend on which loads first.
  /// ApiClient's cache shares their requests.
  Future<List<Movie>> _loadMixed(String language) async {
    const lead = 10;
    final endpoints = [...widget.above, widget.endpoint];
    final lists = await Future.wait([
      for (final e in widget.above)
        _load(e, language).catchError((_) => <Movie>[]),
      _load(widget.endpoint, language),
    ]);
    final shown = <String>{};
    var row = <Movie>[];
    for (final (i, list) in lists.indexed) {
      bool isNew(Movie m) => !shown.contains(m.route);
      bool isRepeat(Movie m) => !isNew(m);
      row = list;
      if (shown.isNotEmpty && list.where(isNew).length < lead) {
        final more = await _load(endpoints[i], language, 2)
            .catchError((_) => <Movie>[]);
        // TMDB can repeat a title across pages.
        final routes = {for (final m in list) m.route};
        row = [...list, ...more.where((m) => routes.add(m.route))];
      }
      row = [...row.where(isNew), ...row.where(isRepeat)];
      shown.addAll(row.take(lead).map((m) => m.route));
    }
    return row;
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<SettingsCubit, SettingsState>(
      listenWhen: (previous, current) => previous.locale != current.locale,
      listener: (context, state) {
        _fetchMovies(state.locale);
      },
      child: _buildContent(context),
    );
  }

  Widget _buildContent(BuildContext context) {
    if (!_isLoading && _movies.isEmpty) return const SizedBox.shrink();
    final cardH = AppSizing.hp(context, 22).clamp(170.0, 240.0);

    return Column(
      children: [
        RowHeader(
            title: widget.title, onSeeAll: _isLoading ? null : _openSeeAll),
        if (_isLoading)
          MovieShimmerList(cardHeight: cardH)
        else if (widget.layout == RowLayout.comingSoon)
          // Not a fixed-height list: the text under each still grows with the font size.
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsetsDirectional.only(start: 20, end: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final m in _movies)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 12),
                    child: ComingSoonCard(key: ValueKey(m.id), movie: m),
                  ),
              ],
            ),
          )
        else
          MovieHorizontalList(
            movies: _movies,
            cardHeight: cardH,
            ranked: widget.layout == RowLayout.top10,
          ),
        const SizedBox(height: 20),
      ],
    );
  }

  void _openSeeAll() {
    final limit = widget.layout == RowLayout.top10 ? '?limit=10' : '';
    context.push('/see-all/${Uri.encodeComponent(widget.endpoint)}$limit',
        extra: widget.title);
  }
}
