import 'package:flutter/material.dart';
import 'package:my_movie/core/localization/translations.dart';
import 'package:my_movie/features/recommendations/domain/entities/recommendation_filter.dart';
import 'package:my_movie/features/shows/presentation/cubit/content_type_cubit.dart';
import 'filters/filter_certification_card.dart';
import 'filters/filter_genre_section.dart';
import 'filters/filter_rating_card.dart';
import 'filters/filter_year_card.dart';

/// The starting filter for the Tonight deck (same defaults the old setup form used).
RecommendationFilter defaultPickFilter() => RecommendationFilter(
      minRating: 3.0,
      maxRating: 10.0,
      yearFrom: 2000,
      yearTo: DateTime.now().year,
      certificationCountry: 'US',
    );

/// How many filters differ from [defaultPickFilter], for the badge on the Filters button.
int activeFilterCount(RecommendationFilter f) {
  final d = defaultPickFilter();
  return [
    f.isForShows,
    f.genreIds.isNotEmpty,
    f.minRating != d.minRating || (f.maxRating ?? 10) != d.maxRating,
    f.certificationMax != null,
    f.originalLanguage != null,
    f.yearFrom != d.yearFrom || f.yearTo != d.yearTo,
  ].where((x) => x).length;
}

/// Opens every Tonight filter in a sheet. Returns the new filter, or null if dismissed.
Future<RecommendationFilter?> showPickFiltersSheet(
    BuildContext context, RecommendationFilter current) {
  return showModalBottomSheet<RecommendationFilter>(
    context: context,
    isScrollControlled: true,
    useRootNavigator: true,
    showDragHandle: true,
    backgroundColor: Theme.of(context).colorScheme.surface,
    shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    builder: (_) => FractionallySizedBox(
      heightFactor: 0.9,
      child: PickFiltersSheet(initial: current),
    ),
  );
}

class PickFiltersSheet extends StatefulWidget {
  final RecommendationFilter initial;
  const PickFiltersSheet({super.key, required this.initial});

  @override
  State<PickFiltersSheet> createState() => _PickFiltersSheetState();
}

class _PickFiltersSheetState extends State<PickFiltersSheet> {
  late Set<int> _genreIds;
  late double _minRating, _maxRating, _yearFrom, _yearTo;
  late String? _certification, _language;
  late bool _isTv;

  @override
  void initState() {
    super.initState();
    _load(widget.initial);
  }

  void _load(RecommendationFilter f) {
    _genreIds = f.genreIds.toSet();
    _minRating = f.minRating;
    _maxRating = f.maxRating ?? 10.0;
    _yearFrom = f.yearFrom.toDouble();
    _yearTo = (f.yearTo ?? DateTime.now().year).toDouble();
    _certification = f.certificationMax;
    _language = f.originalLanguage;
    _isTv = f.isForShows;
  }

  void _setType(bool tv) => setState(() {
        _isTv = tv;
        // Genre ids and age ratings differ between movies and TV.
        _genreIds.clear();
        _certification = null;
      });

  RecommendationFilter get _result => RecommendationFilter(
        genreIds: _genreIds.toList(),
        minRating: _minRating,
        maxRating: _maxRating,
        yearFrom: _yearFrom.round(),
        yearTo: _yearTo.round(),
        certificationCountry: 'US',
        certificationMax: _certification,
        originalLanguage: _language,
        contentType: _isTv ? ContentType.shows : ContentType.movies,
      );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bottom = MediaQuery.of(context).padding.bottom;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 12, 8),
          child: Row(
            children: [
              Expanded(
                child: Text(t.cinema.filters,
                    style: theme.textTheme.headlineSmall
                        ?.copyWith(fontWeight: FontWeight.w800)),
              ),
              TextButton(
                onPressed: () => setState(() => _load(defaultPickFilter())),
                child: Text(t.cinema.reset),
              ),
            ],
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: SegmentedButton<bool>(
                    showSelectedIcon: false,
                    segments: [
                      ButtonSegment(value: false, label: Text(t.search.filters.movies)),
                      ButtonSegment(value: true, label: Text(t.search.filters.tv_shows)),
                    ],
                    selected: {_isTv},
                    onSelectionChanged: (s) => _setType(s.first),
                  ),
                ),
                const SizedBox(height: 20),
                FilterGenreSection(
                  selectedGenreIds: _genreIds,
                  onGenreToggled: (id) => setState(() =>
                      _genreIds.contains(id) ? _genreIds.remove(id) : _genreIds.add(id)),
                  isTv: _isTv,
                ),
                const SizedBox(height: 15),
                FilterRatingCard(
                  minRating: _minRating,
                  maxRating: _maxRating,
                  onChanged: (v) => setState(() {
                    _minRating = v.start;
                    _maxRating = v.end;
                  }),
                ),
                const SizedBox(height: 15),
                FilterCertificationCard(
                  selectedCert: _certification,
                  onChanged: (v) => setState(() => _certification = v),
                  isTv: _isTv,
                ),
                const SizedBox(height: 15),
                _LanguageSelector(
                  selected: _language,
                  onChanged: (v) => setState(() => _language = v),
                ),
                const SizedBox(height: 15),
                FilterYearCard(
                  yearFrom: _yearFrom,
                  yearTo: _yearTo,
                  onChanged: (v) => setState(() {
                    _yearFrom = v.start;
                    _yearTo = v.end;
                  }),
                ),
              ],
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(20, 8, 20, bottom + 16),
          child: SizedBox(
            width: double.infinity,
            height: 56,
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: theme.colorScheme.onSurface,
                foregroundColor: theme.colorScheme.surface,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                textStyle: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
              ),
              onPressed: () => Navigator.of(context).pop(_result),
              child: Text(t.cinema.show_results),
            ),
          ),
        ),
      ],
    );
  }
}

class _LanguageSelector extends StatelessWidget {
  final String? selected;
  final ValueChanged<String?> onChanged;

  const _LanguageSelector({required this.selected, required this.onChanged});

  static const _languages = [
    (null, 'Any'),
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
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(t.search.filters.language,
              style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _languages.map((lang) {
                final isSelected = selected == lang.$1;
                return Padding(
                  padding: const EdgeInsetsDirectional.only(end: 8),
                  child: FilterChip(
                    label: Text(lang.$2),
                    selected: isSelected,
                    onSelected: (_) => onChanged(isSelected ? null : lang.$1),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}
