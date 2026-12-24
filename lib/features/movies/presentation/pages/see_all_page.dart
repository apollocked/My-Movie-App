import 'package:flutter/foundation.dart' show mergeSort;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:my_movie/common/widgets/press_scale.dart';
import 'package:my_movie/core/localization/translations.dart';
import 'package:my_movie/core/network/api_client.dart';
import 'package:my_movie/core/utils/locale_utils.dart';
import 'package:my_movie/core/utils/responsive.dart';
import 'package:my_movie/features/movies/domain/entities/movie.dart';
import 'package:my_movie/features/movies/presentation/blocs/settings_cubit/settings_cubit.dart';
import 'package:my_movie/features/movies/presentation/pages/shimmer_pages/search_shimmer.dart';
import 'package:my_movie/features/movies/presentation/widgets/empty_state_widget.dart';
import '../widgets/movie_poster_card.dart';

/// A film listed under four genres would top all four lists, so genre lists
/// lead with titles mainly of that genre.
List<Movie> seeAllMovies(Map<String, dynamic> data, String endpoint) {
  final movies = Movie.listFromTmdb(data, endpoint);
  final genre =
      int.tryParse(Uri.parse(endpoint).queryParameters['with_genres'] ?? '');
  if (genre != null) {
    int rank(Movie m) => m.genreIds.indexOf(genre);
    // Unlike List.sort, keeps TMDB's order between equals.
    mergeSort(movies, compare: (a, b) => rank(a).compareTo(rank(b)));
  }
  return movies;
}

class SeeAllPage extends StatefulWidget {
  final String title;
  final String endpoint;

  /// Stops here instead of loading more pages (Top 10).
  final int? limit;

  const SeeAllPage(
      {super.key, required this.title, required this.endpoint, this.limit});

  @override
  State<SeeAllPage> createState() => _SeeAllPageState();
}

class _SeeAllPageState extends State<SeeAllPage> {
  final ApiClient _apiClient = ApiClient();
  final List<Movie> _movies = [];
  final ScrollController _scrollController = ScrollController();
  bool _isLoading = true;
  bool _isLoadingMore = false;
  bool _hasMore = true;
  bool _hasError = false;
  int _currentPage = 1;

  @override
  void initState() {
    super.initState();
    _currentPage = 1;
    _fetchMovies();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent - 200 &&
        !_isLoadingMore &&
        _hasMore) {
      _loadMore();
    }
  }

  /// One page and the page count.
  Future<(List<Movie>, int)> _fetchPage(int page) async {
    final locale = context.read<SettingsCubit>().state.locale;
    final data = await _apiClient.get(widget.endpoint,
        params: {'language': getTmdbLanguageCode(locale), 'page': '$page'});
    return (
      seeAllMovies(data, widget.endpoint),
      data['total_pages'] as int? ?? 1
    );
  }

  Future<void> _fetchMovies() async {
    setState(() {
      _isLoading = true;
      _hasError = false;
    });
    try {
      final (movies, totalPages) = await _fetchPage(1);
      if (!mounted) return;
      setState(() {
        _movies.clear();
        _movies.addAll(movies.take(widget.limit ?? movies.length));
        _isLoading = false;
        _currentPage = 1;
        _hasMore = widget.limit == null && _currentPage < totalPages;
      });
    } catch (e) {
      debugPrint('SeeAllPage.fetchMovies error: $e');
      if (mounted) {
        setState(() {
          _isLoading = false;
          _hasError = true;
        });
      }
    }
  }

  Future<void> _loadMore() async {
    setState(() => _isLoadingMore = true);
    _currentPage++;
    try {
      final (movies, totalPages) = await _fetchPage(_currentPage);
      if (!mounted) return;
      setState(() {
        _movies.addAll(movies);
        _isLoadingMore = false;
        _hasMore = _currentPage < totalPages;
      });
    } catch (e) {
      _currentPage--;
      debugPrint('SeeAllPage.loadMore error: $e');
      if (mounted) setState(() => _isLoadingMore = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(widget.title),
      ),
      body: _isLoading
          ? const SearchShimmer()
          : _hasError
              ? EmptyStateWidget(
                  icon: Icons.error_outline_rounded,
                  title: t.common.error_title,
                  subtitle: t.errors.load_failed,
                  onAction: _fetchMovies,
                  actionLabel: t.common.retry)
              : _movies.isEmpty
                  ? EmptyStateWidget(
                      icon: Icons.movie_outlined,
                      title: t.common.empty_list)
                  : CustomScrollView(
                      controller: _scrollController,
                      slivers: [
                        SliverPadding(
                          padding: EdgeInsets.fromLTRB(20, 12, 20,
                              20 + MediaQuery.paddingOf(context).bottom),
                          sliver: SliverGrid.builder(
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: AppSizing.gridColumns(context, mobile: 3, tablet: 4, desktop: 6).toInt(),
                              childAspectRatio: 0.67,
                              crossAxisSpacing: 10,
                              mainAxisSpacing: 10,
                            ),
                            itemCount: _movies.length,
                            itemBuilder: (context, index) {
                              final movie = _movies[index];
                              return PressScale(
                                child: InkWell(
                                  key: ValueKey(movie.route),
                                  onTap: () =>
                                      context.push(movie.route, extra: movie),
                                  borderRadius: BorderRadius.circular(14),
                                  child: MoviePosterCard(
                                      movie: movie, fillWidth: true),
                                ),
                              );
                            },
                          ),
                        ),
                        if (_isLoadingMore)
                          const SliverToBoxAdapter(
                            child: Padding(
                              padding: EdgeInsets.only(bottom: 24),
                              child: Center(
                                child: SizedBox.square(
                                  dimension: 24,
                                  child: CircularProgressIndicator(
                                      strokeWidth: 2),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
    );
  }
}
