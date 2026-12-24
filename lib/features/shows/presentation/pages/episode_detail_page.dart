import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_movie/core/localization/translations.dart';
import 'package:my_movie/core/network/api_client.dart';
import 'package:my_movie/core/utils/locale_utils.dart';
import 'package:my_movie/core/utils/responsive.dart';
import 'package:my_movie/features/movies/presentation/blocs/settings_cubit/settings_cubit.dart';
import 'package:my_movie/features/movies/presentation/widgets/empty_state_widget.dart';
import '../widgets/episode_hero.dart';
import '../widgets/episode_info.dart';
import '../widgets/episode_guest_stars.dart';

class EpisodeDetailPage extends StatefulWidget {
  final int showId;
  final int seasonNumber;
  final int episodeNumber;
  final Map<String, dynamic>? episodeData;

  const EpisodeDetailPage({
    super.key,
    required this.showId,
    required this.seasonNumber,
    required this.episodeNumber,
    this.episodeData,
  });

  @override
  State<EpisodeDetailPage> createState() => _EpisodeDetailPageState();
}

class _EpisodeDetailPageState extends State<EpisodeDetailPage> {
  final ApiClient _apiClient = ApiClient();
  bool _isLoading = true;
  Map<String, dynamic>? _details;

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    try {
      final lang =
          getTmdbLanguageCode(context.read<SettingsCubit>().state.locale);
      final data = await _apiClient.get(
        '/tv/${widget.showId}/season/${widget.seasonNumber}/episode/${widget.episodeNumber}',
        params: {'language': lang},
      );
      if (!mounted) return;
      setState(() {
        _details = data;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('EpisodeDetailPage error: $e');
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (_isLoading && widget.episodeData == null) {
      final block = theme.colorScheme.surfaceContainer;
      Widget bar(double w, double h) => Container(
          width: w,
          height: h,
          decoration: BoxDecoration(
              color: block, borderRadius: BorderRadius.circular(14)));
      return Scaffold(
        appBar: AppBar(),
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              bar(double.infinity, 200),
              const SizedBox(height: 16),
              bar(220, 24),
              const SizedBox(height: 12),
              bar(140, 14),
            ],
          ),
        ),
      );
    }

    if (_details == null && widget.episodeData == null) {
      return Scaffold(
        appBar: AppBar(),
        body: EmptyStateWidget(
          icon: Icons.error_outline_rounded,
          title: t.common.error_title,
          actionLabel: t.common.retry,
          onAction: () {
            setState(() => _isLoading = true);
            _fetchData();
          },
        ),
      );
    }

    final ep = _details ?? widget.episodeData ?? {};
    final epNum = (ep['episode_number'] as num?)?.toInt() ?? widget.episodeNumber;
    final seasonNum = (ep['season_number'] as num?)?.toInt() ?? widget.seasonNumber;
    final stillPath = ep['still_path'] as String? ?? '';
    final overview = ep['overview'] as String? ?? '';
    final guestStars = (ep['guest_stars'] as List?) ?? [];
    final crew = (ep['crew'] as List?) ?? [];

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          EpisodeHero(stillPath: stillPath),
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                  AppSizing.safeHorizontal(context), 8,
                  AppSizing.safeHorizontal(context), 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  EpisodeInfo(
                    seasonNum: seasonNum,
                    epNum: epNum,
                    title: ep['name'] as String? ?? '',
                    rating: (ep['vote_average'] as num?)?.toDouble() ?? 0,
                    runtime: (ep['runtime'] as num?)?.toInt(),
                    airDate: ep['air_date'] as String? ?? '',
                  ),
                  if (overview.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Text(
                      overview,
                      textDirection: directionOf(overview),
                      style: theme.textTheme.bodyLarge?.copyWith(
                          height: 1.6,
                          color: theme.colorScheme.onSurface
                              .withValues(alpha: 0.8)),
                    ),
                  ],
                  if (guestStars.isNotEmpty || crew.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    EpisodeGuestStars(
                      guestStars: guestStars,
                      crew: crew,
                    ),
                  ],
                  SizedBox(height: 24 + MediaQuery.paddingOf(context).bottom),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
