import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:my_movie/common/widgets/press_scale.dart';
import 'package:my_movie/core/localization/translations.dart';
import 'package:my_movie/core/network/api_client.dart';
import 'package:my_movie/core/utils/responsive.dart';
import 'package:my_movie/features/movies/domain/entities/movie.dart';
import 'package:my_movie/features/movies/presentation/pages/shimmer_pages/search_shimmer.dart';
import 'package:my_movie/features/movies/presentation/widgets/empty_state_widget.dart';
import '../widgets/movie_poster_card.dart';

class SeeAllPage extends StatefulWidget {
  final String title;
  final String endpoint;

  const SeeAllPage({super.key, required this.title, required this.endpoint});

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

  bool get _isTvEndpoint =>
      widget.endpoint.startsWith('/tv/') ||
      widget.endpoint.startsWith('/discover/tv');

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

  Future<void> _fetchMovies() async {
    setState(() {
      _isLoading = true;
      _hasError = false;
    });
    try {
      final data = await _apiClient
          .get(widget.endpoint, params: {'page': '1'});
      final results = data['results'] as List? ?? [];
      final movies = _parseMovies(results);
      final totalPages = data['total_pages'] as int? ?? 1;
      if (!mounted) return;
      setState(() {
        _movies.clear();
        _movies.addAll(movies);
        _isLoading = false;
        _currentPage = 1;
        _hasMore = _currentPage < totalPages;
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
      final data = await _apiClient
          .get(widget.endpoint, params: {'page': '$_currentPage'});
      final results = data['results'] as List? ?? [];
      final movies = _parseMovies(results);
      final totalPages = data['total_pages'] as int? ?? 1;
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

  List<Movie> _parseMovies(List list) {
    return list
        .map((json) => Movie(
              id: (json['id'] as num?)?.toInt() ?? 0,
              title: (json['title'] ?? json['name']) as String? ?? '',
              overview: json['overview'] as String? ?? '',
              posterPath: json['poster_path'] as String? ?? '',
              backdropPath: json['backdrop_path'] as String? ?? '',
              releaseDate: (json['release_date'] ?? json['first_air_date']) as String? ?? '',
              voteAverage: (json['vote_average'] as num?)?.toDouble() ?? 0.0,
              originalLanguage: json['original_language'] as String? ?? '',
              isShow: _isTvEndpoint,
            ))
        .toList();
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
                              final route = movie.isShow ? '/show' : '/movie';
                              return PressScale(
                                child: InkWell(
                                  key: ValueKey('movie_${movie.id}'),
                                  onTap: () => context
                                      .push('$route/${movie.id}', extra: movie),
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
