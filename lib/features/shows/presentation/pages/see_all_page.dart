import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:my_movie/common/widgets/press_scale.dart';
import 'package:my_movie/core/localization/translations.dart';
import 'package:my_movie/core/network/api_client.dart';
import 'package:my_movie/core/utils/responsive.dart';
import 'package:my_movie/features/movies/domain/entities/movie.dart';
import 'package:my_movie/features/movies/presentation/pages/shimmer_pages/search_shimmer.dart';
import 'package:my_movie/features/movies/presentation/widgets/empty_state_widget.dart';
import 'package:my_movie/features/movies/presentation/widgets/movie_poster_card.dart';

class ShowSeeAllPage extends StatefulWidget {
  final String title;
  final String endpoint;

  const ShowSeeAllPage({super.key, required this.title, required this.endpoint});

  @override
  State<ShowSeeAllPage> createState() => _ShowSeeAllPageState();
}

class _ShowSeeAllPageState extends State<ShowSeeAllPage> {
  final ApiClient _apiClient = ApiClient();
  final List<Movie> _shows = [];
  final ScrollController _scrollController = ScrollController();
  bool _isLoading = true;
  bool _isLoadingMore = false;
  bool _hasMore = true;
  bool _hasError = false;
  int _currentPage = 1;

  @override
  void initState() {
    super.initState();
    _fetchShows();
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

  Future<void> _fetchShows() async {
    setState(() {
      _isLoading = true;
      _hasError = false;
    });
    try {
      final data = await _apiClient
          .get(widget.endpoint, params: {'page': '1'});
      final results = data['results'] as List? ?? [];
      final shows = _parseShows(results);
      final totalPages = data['total_pages'] as int? ?? 1;
      if (!mounted) return;
      setState(() {
        _shows.clear();
        _shows.addAll(shows);
        _isLoading = false;
        _hasMore = _currentPage < totalPages;
      });
    } catch (e) {
      debugPrint('ShowSeeAllPage.fetchShows error: $e');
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
      final shows = _parseShows(results);
      final totalPages = data['total_pages'] as int? ?? 1;
      if (!mounted) return;
      setState(() {
        _shows.addAll(shows);
        _isLoadingMore = false;
        _hasMore = _currentPage < totalPages;
      });
    } catch (e) {
      _currentPage--;
      debugPrint('ShowSeeAllPage.loadMore error: $e');
      if (mounted) setState(() => _isLoadingMore = false);
    }
  }

  List<Movie> _parseShows(List list) {
    return list
          .map((json) => Movie(
                id: (json['id'] as num?)?.toInt() ?? 0,
                title: (json['name'] ?? json['title']) as String? ?? '',
                overview: json['overview'] as String? ?? '',
                posterPath: json['poster_path'] as String? ?? '',
                backdropPath: json['backdrop_path'] as String? ?? '',
                releaseDate: (json['first_air_date'] ?? json['release_date']) as String? ?? '',
                voteAverage: (json['vote_average'] as num?)?.toDouble() ?? 0.0,
                originalLanguage: json['original_language'] as String? ?? '',
                isShow: true,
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
                  onAction: _fetchShows,
                  actionLabel: t.common.retry)
              : _shows.isEmpty
                  ? EmptyStateWidget(
                      icon: Icons.live_tv_outlined,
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
                            itemCount: _shows.length,
                            itemBuilder: (context, index) {
                              final show = _shows[index];
                              return PressScale(
                                child: InkWell(
                                  key: ValueKey('show_${show.id}'),
                                  onTap: () => context
                                      .push('/show/${show.id}', extra: show),
                                  borderRadius: BorderRadius.circular(14),
                                  child: MoviePosterCard(
                                      movie: show, fillWidth: true),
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
