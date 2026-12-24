import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:my_movie/core/localization/translations.dart';
import 'package:my_movie/core/network/api_client.dart';
import 'package:my_movie/core/theme/app_colors.dart';
import 'package:my_movie/core/utils/locale_utils.dart';
import 'package:my_movie/features/movies/domain/entities/movie.dart';
import 'package:my_movie/features/movies/presentation/blocs/settings_cubit/settings_cubit.dart';
import 'package:my_movie/features/movies/presentation/blocs/settings_cubit/settings_state.dart';
import 'package:my_movie/features/recommendations/domain/entities/recommendation_filter.dart';
import '../blocs/recommendation_bloc.dart';
import '../blocs/recommendation_event.dart';
import '../blocs/recommendation_state.dart';
import '../widgets/pick_filters_sheet.dart';
import '../widgets/swipe/swipe_card_stack.dart';
import '../widgets/swipe/swipe_state_views.dart';

/// The Tonight tab: the swipe deck opens straight away. Genre chips give a quick
/// change; every other filter lives in the Filters sheet.
class PickPage extends StatefulWidget {
  const PickPage({super.key});

  @override
  State<PickPage> createState() => _PickPageState();
}

class _PickPageState extends State<PickPage> {
  final ApiClient _apiClient = ApiClient();
  final _deckKey = GlobalKey<SwipeCardStackState>();
  RecommendationFilter _filter = defaultPickFilter();
  String _fullOverview = '';
  int? _lastFetchedId;

  RecommendationBloc get _bloc => context.read<RecommendationBloc>();
  String get _lang => getTmdbLanguageCode(context.read<SettingsCubit>().state.locale);

  @override
  void initState() {
    super.initState();
    final s = _bloc.state;
    if (s is RecommendationLoaded && s.currentMovie != null) {
      _fetchFullOverview(s.currentMovie!.id);
    } else {
      _load();
    }
  }

  void _load() => _bloc.add(LoadRecommendations(filter: _filter, language: _lang));

  void _apply(RecommendationFilter f) {
    setState(() => _filter = f);
    _load();
  }

  Future<void> _openFilters() async {
    final f = await showPickFiltersSheet(context, _filter);
    if (f != null && mounted) _apply(f);
  }

  Future<void> _fetchFullOverview(int id) async {
    if (_lastFetchedId == id) return;
    _lastFetchedId = id;
    try {
      final endpoint = _filter.isForShows ? '/tv/$id' : '/movie/$id';
      final data = await _apiClient.get(endpoint, params: {'language': _lang});
      if (mounted) setState(() => _fullOverview = (data['overview'] as String?) ?? '');
    } catch (e) {
      debugPrint('PickPage.fetchFullOverview error: $e');
      if (mounted) setState(() => _fullOverview = '');
    }
  }

  void _skip() {
    _bloc.add(const SwipeMovieLeft());
    _loadMoreIfNeeded();
  }

  void _save() {
    final s = _bloc.state;
    if (s is RecommendationLoaded && s.currentMovie != null) {
      _bloc.add(SwipeMovieRight(s.currentMovie!.id));
      _loadMoreIfNeeded();
    }
  }

  void _loadMoreIfNeeded() {
    final s = _bloc.state;
    if (s is RecommendationLoaded && s.movies.length - s.currentIndex <= 3) {
      _bloc.add(LoadMoreRecommendations(filter: _filter, language: _lang));
    }
  }

  void _openDetails(Movie m) =>
      context.push(_filter.isForShows ? '/show/${m.id}' : '/movie/${m.id}', extra: m);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final count = activeFilterCount(_filter);

    return Scaffold(
      body: MultiBlocListener(
        listeners: [
          BlocListener<SettingsCubit, SettingsState>(
            listenWhen: (a, b) => a.locale != b.locale,
            listener: (_, __) => _load(),
          ),
          BlocListener<RecommendationBloc, RecommendationState>(
            listenWhen: (a, b) =>
                b is RecommendationLoaded &&
                (a is! RecommendationLoaded || a.currentMovie?.id != b.currentMovie?.id),
            listener: (_, s) {
              final m = (s as RecommendationLoaded).currentMovie;
              if (m == null) return;
              setState(() => _fullOverview = '');
              _fetchFullOverview(m.id);
            },
          ),
        ],
        child: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(t.cinema.nav_tonight,
                          style: theme.textTheme.headlineMedium
                              ?.copyWith(fontWeight: FontWeight.w800)),
                    ),
                    Badge(
                      isLabelVisible: count > 0,
                      label: Text('$count'),
                      child: OutlinedButton.icon(
                        onPressed: _openFilters,
                        icon: const Icon(Icons.tune_rounded, size: 20),
                        label: Text(t.cinema.filters),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          minimumSize: const Size(0, 44),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              _GenreChips(filter: _filter, onChanged: _apply),
              const SizedBox(height: 8),
              Expanded(
                child: BlocBuilder<RecommendationBloc, RecommendationState>(
                  builder: (_, s) => switch (s) {
                    RecommendationError() => _clearNav(
                        ErrorSwipeView(message: t.errors.request_failed, onRetry: _load)),
                    RecommendationEmpty() => _clearNav(EmptySwipeView(
                        message: s.message.isNotEmpty ? s.message : t.swipe.empty_no_movies,
                        onChangeFilters: _openFilters)),
                    AllSwiped() => _clearNav(AllSwipedView(
                        count: s.watchLaterIds.length,
                        onRefine: _openFilters,
                        onViewWatchLater: () => context.go('/profile'))),
                    RecommendationLoaded(:final currentMovie?) => _deck(s, currentMovie),
                    RecommendationLoaded() => _clearNav(AllSwipedView(
                        count: s.watchLaterIds.length,
                        onRefine: _openFilters,
                        onViewWatchLater: () => context.go('/profile'))),
                    _ => _skeleton(),
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Clear the floating tab bar (70 high plus its margin).
  double get _navSpace => MediaQuery.of(context).padding.bottom + 104;

  Widget _clearNav(Widget child) =>
      Padding(padding: EdgeInsets.only(bottom: _navSpace), child: child);

  Widget _skeleton() => Padding(
        padding: EdgeInsets.fromLTRB(20, 0, 20, _navSpace + 82),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainer,
            borderRadius: BorderRadius.circular(28),
          ),
          child: const SizedBox.expand(),
        ),
      );

  Widget _deck(RecommendationLoaded s, Movie movie) {
    return Padding(
      padding: EdgeInsets.only(bottom: _navSpace),
      child: Column(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: SwipeCardStack(
                key: _deckKey,
                movie: movie,
                index: s.currentIndex,
                next: s.currentIndex + 1 < s.movies.length
                    ? s.movies[s.currentIndex + 1]
                    : null,
                fullOverview: _fullOverview,
                onSwipeLeft: _skip,
                onSwipeRight: _save,
                onTap: () => _openDetails(movie),
              ),
            ),
          ),
          const SizedBox(height: 14),
          _DeckActions(
            canUndo: s.canUndo,
            onUndo: () => _bloc.add(const UndoSwipe()),
            onSkip: () => _deckKey.currentState?.fling(-1),
            onSave: () => _deckKey.currentState?.fling(1),
            onDetails: () => _openDetails(movie),
          ),
        ],
      ),
    );
  }
}

class _GenreChips extends StatelessWidget {
  final RecommendationFilter filter;
  final ValueChanged<RecommendationFilter> onChanged;

  const _GenreChips({required this.filter, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final g = t.genres, gt = t.genres_tv;
    final options = filter.isForShows
        ? [(35, g.g_35), (18, g.g_18), (10765, gt.g_10765), (9648, g.g_9648), (80, g.g_80), (10759, gt.g_10759), (16, g.g_16)]
        : [(35, g.g_35), (53, g.g_53), (18, g.g_18), (878, g.g_878), (27, g.g_27), (10749, g.g_10749), (28, g.g_28), (16, g.g_16)];
    final chips = [(null, t.cinema.anything), ...options];

    return SizedBox(
      height: MediaQuery.textScalerOf(context).scale(14) + 34,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: chips.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final (id, label) = chips[i];
          final selected = id == null
              ? filter.genreIds.isEmpty
              : filter.genreIds.length == 1 && filter.genreIds.first == id;
          return ChoiceChip(
            label: Text(label),
            selected: selected,
            showCheckmark: false,
            onSelected: (_) {
              if (!selected) onChanged(filter.copyWith(genreIds: id == null ? [] : [id]));
            },
          );
        },
      ),
    );
  }
}

class _DeckActions extends StatelessWidget {
  final bool canUndo;
  final VoidCallback onUndo, onSkip, onSave, onDetails;

  const _DeckActions({
    required this.canUndo,
    required this.onUndo,
    required this.onSkip,
    required this.onSave,
    required this.onDetails,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    Widget round(IconData icon, String tip, VoidCallback? onTap, double size,
        {Color? fill, Color? iconColor}) {
      return Tooltip(
        message: tip,
        child: Material(
          color: fill ?? cs.surfaceContainer,
          shape: CircleBorder(side: fill != null ? BorderSide.none : BorderSide(color: cs.outline)),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: SizedBox(
              width: size,
              height: size,
              child: Icon(icon,
                  size: size * 0.42,
                  color: onTap == null
                      ? cs.onSurface.withValues(alpha: 0.3)
                      : iconColor ?? cs.onSurface),
            ),
          ),
        ),
      );
    }

    // Undo and skip stay on the left in RTL too, matching the swipe directions.
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          round(Icons.undo_rounded, t.cinema.undo, canUndo ? onUndo : null, 52),
          const SizedBox(width: 18),
          round(Icons.close_rounded, t.swipe.skip, onSkip, 68,
              iconColor: cs.tertiary),
          const SizedBox(width: 18),
          round(Icons.bookmark_add_outlined, t.swipe.save, onSave, 68,
              fill: AppColors.saveGreen, iconColor: Colors.white),
          const SizedBox(width: 18),
          round(Icons.info_outline_rounded, t.cinema.details, onDetails, 52),
        ],
      ),
    );
  }
}
