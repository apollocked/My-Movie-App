import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:my_movie/common/widgets/press_scale.dart';
import 'package:my_movie/core/utils/locale_utils.dart';
import 'package:my_movie/features/movies/presentation/blocs/settings_cubit/settings_cubit.dart';
import 'package:my_movie/core/di/injection.dart';
import 'package:my_movie/core/localization/translations.dart';
import 'package:my_movie/core/utils/responsive.dart';
import 'package:my_movie/features/movies/data/services/search_history_service.dart';
import 'package:my_movie/features/movies/presentation/blocs/search_bloc/search_bloc.dart';
import 'package:my_movie/features/movies/presentation/blocs/search_bloc/search_event.dart';
import 'package:my_movie/features/movies/presentation/blocs/search_bloc/search_state.dart';
import 'package:my_movie/features/movies/presentation/pages/shimmer_pages/search_shimmer.dart';
import 'package:my_movie/features/movies/presentation/widgets/empty_state_widget.dart';
import 'package:my_movie/features/movies/presentation/widgets/movie_poster_card.dart';
import 'package:my_movie/features/movies/presentation/widgets/search/search_field.dart';
import 'package:my_movie/features/movies/presentation/widgets/search/search_filter_chips.dart';
import 'package:my_movie/features/movies/presentation/widgets/search/search_history_section.dart';
import 'package:my_movie/features/movies/presentation/widgets/search/category_browser.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final _searchController = TextEditingController();
  final _historyService = getIt<SearchHistoryService>();
  final _searchHistory = <String>[];
  var _selectedFilter = 'All';
  String? _selectedLanguage;
  var _showHistory = true;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    final h = await _historyService.getHistory();
    if (mounted) {
      setState(() => _searchHistory
        ..clear()
        ..addAll(h));
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    setState(() => _showHistory = query.trim().isEmpty);
    _debounce?.cancel();
    if (query.trim().isNotEmpty) {
      _debounce = Timer(const Duration(milliseconds: 350), () {
        if (!mounted) return;
        context.read<SearchBloc>().add(ExecuteSearch(
            query: query,
            filter: _selectedFilter,
            language:
                getTmdbLanguageCode(context.read<SettingsCubit>().state.locale),
            originalLanguage: _selectedLanguage));
      });
    } else {
      context.read<SearchBloc>().add(const ClearSearch());
    }
  }

  void _executeSearch(String query) {
    _debounce?.cancel();
    _searchController.text = query;
    _onSearchChanged(query);
    _historyService.addQuery(query);
    setState(() => _searchHistory
      ..remove(query)
      ..insert(0, query));
  }

  void _onFilterChanged(String filter) {
    setState(() => _selectedFilter = filter);
    _debounce?.cancel();
    if (_searchController.text.trim().isNotEmpty) {
      _debounce = Timer(const Duration(milliseconds: 350), () {
        if (!mounted) return;
        context.read<SearchBloc>().add(ExecuteSearch(
            query: _searchController.text,
            filter: filter,
            language:
                getTmdbLanguageCode(context.read<SettingsCubit>().state.locale),
            originalLanguage: _selectedLanguage));
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bottom = MediaQuery.of(context).padding.bottom;
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        titleSpacing: 20,
        title: Text(t.search.explore,
            style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800)),
      ),
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
              child: SearchField(
                  controller: _searchController,
                  onChanged: _onSearchChanged,
                  onSubmitted: (q) {
                    if (q.trim().isNotEmpty) _executeSearch(q.trim());
                  }),
            ),
            // These narrow a search, so they appear once there is one.
            if (!_showHistory) ...[
            SearchFilterChips(
                selectedFilter: _selectedFilter,
                onFilterChanged: _onFilterChanged),
            const SizedBox(height: 4),
            _LanguageFilterChip(
              selected: _selectedLanguage,
              onChanged: (v) {
                setState(() => _selectedLanguage = v);
                if (_searchController.text.trim().isNotEmpty) {
                  context.read<SearchBloc>().add(ExecuteSearch(
                      query: _searchController.text,
                      filter: _selectedFilter,
                      language: getTmdbLanguageCode(
                          context.read<SettingsCubit>().state.locale),
                      originalLanguage: v));
                }
              },
            ),
            const SizedBox(height: 4),
            ],
            Expanded(child: _buildMovieSearch(bottom)),
          ],
        ),
      ),
    );
  }

  Widget _buildMovieSearch(double bottom) {
    return BlocBuilder<SearchBloc, SearchState>(builder: (context, state) {
      if (state is SearchLoading) return const SearchShimmer();
      if (state is SearchLoaded) {
        if (state.results.isEmpty) {
          return Padding(
            padding: EdgeInsets.only(bottom: bottom + 100),
            child: EmptyStateWidget(
                icon: Icons.search_off_rounded,
                title: t.search.no_results,
                subtitle: t.search.no_results_subtitle),
          );
        }
        return GridView.builder(
          padding: EdgeInsets.fromLTRB(20, 12, 20, bottom + 120),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: AppSizing.gridColumns(context, mobile: 3, tablet: 4, desktop: 6).toInt(),
              childAspectRatio: 0.67,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10),
          itemCount: state.results.length,
          itemBuilder: (context, index) {
            final movie = state.results[index];
            return PressScale(
              child: InkWell(
                  key: ValueKey('search_${movie.isShow}_${movie.isPerson}_${movie.id}'),
                  onTap: () => movie.isPerson
                      ? context.push('/person/${movie.id}', extra: {
                          'name': movie.title,
                          'profilePath': movie.posterPath
                        })
                      : context.push(
                          '/${movie.isShow ? 'show' : 'movie'}/${movie.id}',
                          extra: movie),
                  borderRadius: BorderRadius.circular(14),
                  child: MoviePosterCard(movie: movie, fillWidth: true)));
          },
        );
      }
      if (state is SearchError) {
        return EmptyStateWidget(
            icon: Icons.error_outline_rounded,
            title: t.common.error_title,
            subtitle: t.errors.search_failed,
            onAction: () {
              if (_searchController.text.isNotEmpty) {
                context.read<SearchBloc>().add(ExecuteSearch(
                    query: _searchController.text,
                    filter: _selectedFilter,
                    language: getTmdbLanguageCode(
                        context.read<SettingsCubit>().state.locale),
                    originalLanguage: _selectedLanguage));
              }
            },
            actionLabel: t.common.retry);
      }
      if (_showHistory) {
        return ListView(
          padding: EdgeInsets.fromLTRB(0, 0, 0, bottom + 120),
          children: [
            if (_searchHistory.isNotEmpty)
              SearchHistorySection(
                history: _searchHistory,
                onClear: () async {
                  await _historyService.clear();
                  _searchHistory.clear();
                  if (mounted) setState(() {});
                },
                onRemove: (q) async {
                  await _historyService.removeQuery(q);
                  _loadHistory();
                },
                onTap: _executeSearch,
              ),
            const CategoryBrowser(),
          ],
        );
      }
      return const SizedBox.shrink();
    });
  }
}

class _LanguageFilterChip extends StatelessWidget {
  final String? selected;
  final ValueChanged<String?> onChanged;

  const _LanguageFilterChip({required this.selected, required this.onChanged});

  // Language names are endonyms on purpose; only "All" is translated.
  static const _items = [
    (null, ''),
    ('en', 'English'),
    ('ko', '한국어'),
    ('ja', '日本語'),
    ('fr', 'Français'),
    ('es', 'Español'),
    ('de', 'Deutsch'),
    ('hi', 'हिन्दी'),
    ('zh', '中文'),
    ('ar', 'العربية'),
    ('tr', 'Türkçe'),
    ('it', 'Italiano'),
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        children: _items.map((lang) {
          final isSelected = selected == lang.$1;
          return Padding(
            padding: const EdgeInsetsDirectional.only(end: 8),
            child: ChoiceChip(
              // Says what "All" means here: the row above starts with "All" too.
              label: Text(lang.$1 == null
                  ? '${t.search.filters.language}: ${t.search.filters.all}'
                  : lang.$2),
              selected: isSelected,
              showCheckmark: false,
              onSelected: (_) => onChanged(isSelected ? null : lang.$1),
            ),
          );
        }).toList(),
      ),
    );
  }
}
