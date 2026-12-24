import 'package:flutter/material.dart';
import 'package:my_movie/core/localization/translations.dart';
import 'package:my_movie/core/network/api_client.dart';
import 'package:my_movie/core/utils/locale_utils.dart';
import 'package:my_movie/features/movies/domain/entities/movie.dart';
import 'package:my_movie/features/shows/data/models/show_model.dart';
import '../widgets/person/person_profile_header.dart';
import '../widgets/person/credit_horizontal_list.dart';
import '../widgets/actor_detail/actor_info_row.dart';
import '../widgets/actor_detail/actor_section_header.dart';
import '../widgets/actor_detail/actor_biography_card.dart';
import '../widgets/empty_state_widget.dart';

class DirectorDetailPage extends StatefulWidget {
  final int personId;
  final Map<String, dynamic>? data;

  const DirectorDetailPage({super.key, required this.personId, this.data});

  @override
  State<DirectorDetailPage> createState() => _DirectorDetailPageState();
}

class _DirectorDetailPageState extends State<DirectorDetailPage> {
  final ApiClient _apiClient = ApiClient();
  Map<String, dynamic>? _person;
  List<Movie> _movieCredits = [];
  List<Movie> _tvCredits = [];
  bool _isLoading = true;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    try {
      final person = await _apiClient.get('/person/${widget.personId}',
          params: {'append_to_response': 'movie_credits,tv_credits'});

      final movieCrew = (person['movie_credits'] as Map<String, dynamic>?)?['crew'] as List? ?? [];
      final tvCrew = (person['tv_credits'] as Map<String, dynamic>?)?['crew'] as List? ?? [];

      // Best known first.
      int byVotes(dynamic a, dynamic b) => ((b['vote_count'] as num?) ?? 0)
          .compareTo((a['vote_count'] as num?) ?? 0);
      movieCrew.sort(byVotes);
      tvCrew.sort(byVotes);

      final movies = movieCrew
          .where((c) => c['job'] == 'Director')
          .map((j) => Movie(
            id: (j['id'] as num?)?.toInt() ?? 0,
            title: j['title'] as String? ?? '',
            overview: j['overview'] as String? ?? '',
            posterPath: j['poster_path'] as String? ?? '',
            backdropPath: j['backdrop_path'] as String? ?? '',
            releaseDate: j['release_date'] as String? ?? '',
            voteAverage: (j['vote_average'] as num?)?.toDouble() ?? 0.0,
            originalLanguage: j['original_language'] as String? ?? '',
          ))
          .toList();

      final tvShows = tvCrew
          .where((c) => c['job'] == 'Director')
          .map((j) => ShowModel.fromJson(j as Map<String, dynamic>).toMovie())
          .toList();

      if (!mounted) return;
      setState(() {
        _person = person;
        _movieCredits = movies;
        _tvCredits = tvShows;
        _isLoading = false;
        _failed = false;
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _failed = true;
        });
      }
    }
  }

  void _retry() {
    setState(() {
      _isLoading = true;
      _failed = false;
    });
    _fetchData();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final name = _person?['name'] as String? ?? widget.data?['name'] as String? ?? '';
    final profilePath = _person?['profile_path'] as String? ??
        widget.data?['profilePath'] as String? ?? '';
    final biography = _person?['biography'] as String? ?? '';
    final knownFor = _person?['known_for_department'] as String? ?? '';
    final birthDay = _person?['birthday'] as String? ?? '';
    final placeOfBirth = _person?['place_of_birth'] as String? ?? '';

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(),
      body: _failed && _person == null
          ? EmptyStateWidget(
              icon: Icons.error_outline_rounded,
              title: t.common.error_title,
              subtitle: t.errors.load_failed,
              onAction: _retry,
              actionLabel: t.common.retry)
          : RefreshIndicator(
        onRefresh: _fetchData,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.only(bottom: 20),
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
            PersonProfileHeader(
                name: name,
                profilePath: profilePath,
                knownFor: knownFor),
            if (_isLoading) const PersonDetailSkeleton(),
            if (birthDay.isNotEmpty || placeOfBirth.isNotEmpty) ...[
              const SizedBox(height: 20),
              if (birthDay.isNotEmpty)
                ActorInfoRow(
                    icon: Icons.cake_outlined,
                    text: '${t.director.born} ${formatDate(context, birthDay)}'),
              if (placeOfBirth.isNotEmpty) const SizedBox(height: 8),
              if (placeOfBirth.isNotEmpty)
                ActorInfoRow(
                    icon: Icons.location_on_outlined, text: placeOfBirth),
            ],
            if (biography.isNotEmpty) ...[
              const SizedBox(height: 24),
              ActorSectionHeader(title: t.director.biography),
              const SizedBox(height: 12),
              ActorBiographyCard(biography: biography),
            ],
                ],
              ),
            ),
            if (_movieCredits.isNotEmpty)
              CreditHorizontalList(
                  label: t.search.filters.movies,
                  items: _movieCredits),
            if (_tvCredits.isNotEmpty)
              CreditHorizontalList(
                  label: t.search.filters.tv_shows,
                  items: _tvCredits,
                  isTv: true),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
