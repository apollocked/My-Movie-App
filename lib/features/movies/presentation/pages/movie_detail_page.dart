import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:my_movie/common/widgets/fade_in_up.dart';
import 'package:my_movie/core/utils/responsive.dart';
import 'package:my_movie/features/movies/presentation/widgets/poster_hero.dart';
import 'package:my_movie/features/movies/presentation/widgets/trailer_feedback.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';
import 'package:my_movie/core/network/api_client.dart';
import 'package:my_movie/core/utils/locale_utils.dart';
import 'package:my_movie/core/localization/translations.dart';
import 'package:my_movie/features/movies/presentation/widgets/empty_state_widget.dart';
import 'package:my_movie/features/movies/presentation/blocs/settings_cubit/settings_cubit.dart';
import 'package:my_movie/features/movies/domain/entities/movie.dart';
import '../widgets/movie_detail/movie_detail_info.dart';
import '../widgets/movie_detail/cast_section.dart';
import '../widgets/movie_detail/poster_tint.dart';
import '../widgets/movie_detail/recommendations_section.dart';

class MovieDetailPage extends StatefulWidget {
  final Movie? movie;
  final int movieId;
  final bool autoPlayTrailer;
  const MovieDetailPage({super.key, this.movie, required this.movieId, this.autoPlayTrailer = false});
  @override
  State<MovieDetailPage> createState() => _MovieDetailPageState();
}

class _MovieDetailPageState extends State<MovieDetailPage> {
  final ApiClient _apiClient = ApiClient();
  YoutubePlayerController? _ytController;
  StreamSubscription? _ytSubscription;
  String? _trailerKey;
  bool _hasTrailer = false, _trailerBlocked = false, _isLoading = true;
  Map<String, dynamic>? _details;
  List<Movie> _recommendations = [];
  List<dynamic> _cast = [], _crew = [];

  static const _tintFade = Duration(milliseconds: 600);

  @override
  void initState() { super.initState(); _fetchData(); }

  Future<void> _fetchData() async {
    try {
      final lang = getTmdbLanguageCode(context.read<SettingsCubit>().state.locale);
      final data = await _apiClient.get('/movie/${widget.movieId}',
          params: {'append_to_response': 'videos,credits', 'language': lang,
            // Few trailers exist in Arabic, so allow the English one too.
            'include_video_language': '${lang.split('-').first},en'});
      if (!mounted) return;
      String? trailerKey;
      final videos = (data['videos']?['results'] as List?)?? [];
      if (videos.isNotEmpty) {
        final t = videos.firstWhere(
          (v) => v['site'] == 'YouTube' && v['type'] == 'Trailer',
          orElse: () => videos.firstWhere((v) => v['site'] == 'YouTube', orElse: () => null));
        if (t != null) trailerKey = t['key'];
      }
      if (trailerKey != null) {
        _trailerKey = trailerKey;
        _trailerBlocked = false;
        _ytController?.close();
        _ytSubscription?.cancel();
        _ytController = YoutubePlayerController(
            params: const YoutubePlayerParams(showControls: true, showFullscreenButton: true, mute: false));
        // Loading starts the sound; only "Watch trailer" may do that.
        widget.autoPlayTrailer
            ? _ytController!.loadVideoById(videoId: trailerKey)
            : _ytController!.cueVideoById(videoId: trailerKey);
        _ytSubscription = _ytController!.stream.listen((value) {
          if (mounted && value.error != YoutubeError.none) setState(() => _trailerBlocked = true);
        });
      }
      final credits = data['credits'] as Map<String, dynamic>?;
      final cl = credits?['cast'] as List? ?? [];
      final cw = credits?['crew'] as List? ?? [];
      List<Movie> recs = [];
      try {
        final recData = await _apiClient.get(
            '/movie/${widget.movieId}/recommendations', params: {'language': lang});
        recs = ((recData['results'] as List?) ?? []).map((json) => Movie(
          id: (json['id'] as num?)?.toInt() ?? 0, title: json['title'] as String? ?? '',
          overview: json['overview'] as String? ?? '', posterPath: json['poster_path'] as String? ?? '',
          backdropPath: json['backdrop_path'] as String? ?? '', releaseDate: json['release_date'] as String? ?? '',
          voteAverage: (json['vote_average'] as num?)?.toDouble() ?? 0.0,
          originalLanguage: json['original_language'] as String? ?? '',
        )).toList();
      } catch (e) {
        debugPrint('MovieDetailPage.recommendations error: $e');
      }
      if (!mounted) return;
      setState(() {
        _details = data; _hasTrailer = trailerKey != null; _isLoading = false;
        _cast = cl; _crew = cw; _recommendations = recs;
      });
    } catch (e) {
      debugPrint('MovieDetailPage error: $e');
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _ytController?.close();
    _ytController = null;
    _ytSubscription?.cancel();
    _ytSubscription = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final uid = FirebaseAuth.instance.currentUser?.uid;
    // A title we already know shows at once; details fill in.
    if (_isLoading && widget.movie == null) {
      Widget bar(double w, double h) => Container(width: w, height: h, decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainer, borderRadius: BorderRadius.circular(14)));
      return Scaffold(appBar: AppBar(), body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          bar(double.infinity, 220), const SizedBox(height: 16), bar(240, 32), const SizedBox(height: 12), bar(160, 14),
        ]),
      ));
    }
    if (widget.movie == null && _details == null) {
      return Scaffold(appBar: AppBar(), body: EmptyStateWidget(
        icon: Icons.error_outline_rounded, title: t.common.error_title, subtitle: t.errors.load_failed, actionLabel: t.common.retry,
        onAction: () { setState(() => _isLoading = true); _fetchData(); },
      ));
    }
    final currentMovie = widget.movie ?? Movie(
      id: widget.movieId, title: _details?['title'] as String? ?? '',
      overview: _details?['overview'] as String? ?? '', posterPath: _details?['poster_path'] as String? ?? '',
      backdropPath: _details?['backdrop_path'] as String? ?? '', releaseDate: _details?['release_date'] as String? ?? '',
      voteAverage: (_details?['vote_average'] as num?)?.toDouble() ?? 0.0,
      originalLanguage: _details?['original_language'] as String? ?? '',
    );
    final runtime = (_details?['runtime'] as num?)?.toInt() ?? 0;
    return PosterTint(movie: currentMovie, builder: (background) => Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: RefreshIndicator(
        onRefresh: _fetchData,
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverAppBar(
              expandedHeight: AppSizing.hp(context, 34).clamp(240, 420), pinned: true,
              backgroundColor: background,
              // A dark disc keeps the arrow readable on the photo and on the collapsed bar.
              leadingWidth: 68,
              leading: Padding(padding: const EdgeInsetsDirectional.fromSTEB(20, 4, 0, 4), child: BackButton(style: IconButton.styleFrom(backgroundColor: Colors.black54, foregroundColor: Colors.white))),
              flexibleSpace: FlexibleSpaceBar(
                // Keeps the soft lower edge in view while scrolling.
                collapseMode: CollapseMode.pin,
                background: Stack(fit: StackFit.expand, children: [
                  PosterHero(
                    movie: widget.movie ?? currentMovie,
                    child: _hasTrailer && !_trailerBlocked && _ytController != null
                        ? YoutubePlayer(controller: _ytController!)
                        : TrailerFallback(imageUrl: currentMovie.fullBackdropUrl),
                  ),
                  // One point past the photo, or a thin line of it shows below.
                  Positioned(left: 0, right: 0, top: 0, bottom: -1, child: IgnorePointer(child: AnimatedContainer(duration: _tintFade, decoration: BoxDecoration(
                    gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
                      colors: [Colors.transparent, background.withValues(alpha: 0), background], stops: const [0.0, 0.55, 1.0]),
                  )))),
                ]),
              ),
            ),
            SliverToBoxAdapter(
              // The poster's colour runs on under the photo and fades out.
              child: AnimatedContainer(
                duration: _tintFade,
                decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
                    colors: [background, theme.scaffoldBackgroundColor])),
                padding: EdgeInsets.fromLTRB(AppSizing.safeHorizontal(context), 8, AppSizing.safeHorizontal(context), 24),
                child: MovieDetailInfo(movie: currentMovie, uid: uid, overview: _details?['overview'], trailerKey: _hasTrailer ? _trailerKey : null, loading: _isLoading,
                    length: runtime > 0 ? t.movie_detail.show.minutes(runtime) : null),
              ),
            ),
            SliverToBoxAdapter(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                if (_details != null) ...[
                  FadeInUp(order: 1, child: CastSection(cast: _cast, crew: _crew)),
                  const SizedBox(height: 24),
                  FadeInUp(order: 2, child: RecommendationsSection(movies: _recommendations)),
                ],
                SizedBox(height: 24 + MediaQuery.paddingOf(context).bottom),
              ]),
            ),
          ],
        ),
      ),
    ));
  }
}
