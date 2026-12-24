import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:my_movie/common/widgets/press_scale.dart';
import 'package:my_movie/core/localization/translations.dart';
import 'package:my_movie/core/network/api_client.dart';
import 'package:my_movie/core/theme/app_colors.dart';
import 'package:my_movie/core/utils/locale_utils.dart';
import 'package:my_movie/core/utils/responsive.dart';
import 'package:my_movie/features/movies/presentation/blocs/settings_cubit/settings_cubit.dart';

class SeasonEpisodeSection extends StatefulWidget {
  final int showId;
  final List<dynamic> seasons;

  const SeasonEpisodeSection({
    super.key,
    required this.showId,
    required this.seasons,
  });

  @override
  State<SeasonEpisodeSection> createState() => _SeasonEpisodeSectionState();
}

class _SeasonEpisodeSectionState extends State<SeasonEpisodeSection> {
  int? _expandedSeason;
  final Map<int, List<Map<String, dynamic>>> _episodeCache = {};
  final Map<int, bool> _loadingSeason = {};
  final ApiClient _api = ApiClient();

  Future<void> _fetchEpisodes(int seasonNumber) async {
    if (_episodeCache.containsKey(seasonNumber)) return;
    setState(() => _loadingSeason[seasonNumber] = true);
    try {
      final data = await _api.get(
        '/tv/${widget.showId}/season/$seasonNumber',
        params: {
          'language':
              getTmdbLanguageCode(context.read<SettingsCubit>().state.locale)
        },
      );
      final episodes =
          (data['episodes'] as List?)?.cast<Map<String, dynamic>>() ?? [];
      if (mounted) {
        setState(() {
          _episodeCache[seasonNumber] = episodes;
          _loadingSeason[seasonNumber] = false;
        });
      }
    } catch (e) {
      debugPrint('SeasonEpisodeSection.fetchEpisodes error: $e');
      if (mounted) setState(() => _loadingSeason[seasonNumber] = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final validSeasons = widget.seasons
        .where((s) => (s['season_number'] as num?)?.toInt() != 0)
        .toList();
    if (validSeasons.isEmpty) return const SizedBox.shrink();

    final selected = validSeasons.firstWhere(
      (s) => (s['season_number'] as num?)?.toInt() == _expandedSeason,
      orElse: () => validSeasons.first,
    );
    final sn = (selected['season_number'] as num?)?.toInt() ?? 0;
    final epCount = (selected['episode_count'] as num?)?.toInt() ?? 0;
    // Fetch once per season; an attempted season stays in _loadingSeason.
    if (!_loadingSeason.containsKey(sn)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _fetchEpisodes(sn);
      });
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(t.movie_detail.show.seasons_and_episodes,
            style: theme.textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          clipBehavior: Clip.none,
          child: Row(
            children: validSeasons.map((s) {
              final n = (s['season_number'] as num?)?.toInt() ?? 0;
              final name = s['name'] as String? ?? '';
              return Padding(
                padding: const EdgeInsetsDirectional.only(end: 8),
                child: ChoiceChip(
                  // "Season 2" is translated, a season's own name is kept.
                  label: Text(
                      name.isEmpty || RegExp(r'^Season \d+$').hasMatch(name)
                          ? '${t.movie_detail.show.season} $n'
                          : name),
                  selected: n == sn,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _expandedSeason = n),
                ),
              );
            }).toList(),
          ),
        ),
        if (epCount > 0) ...[
          const SizedBox(height: 8),
          Text('$epCount ${t.movie_detail.show.episodes}',
              style: theme.textTheme.bodySmall
                  ?.copyWith(color: theme.hintColor)),
        ],
        const SizedBox(height: 8),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: KeyedSubtree(
            key: ValueKey('season_$sn'),
            child: _buildEpisodeList(theme, sn),
          ),
        ),
      ],
    );
  }

  Widget _buildEpisodeList(ThemeData theme, int seasonNumber) {
    final episodes = _episodeCache[seasonNumber];
    if (episodes == null && _loadingSeason[seasonNumber] != false) {
      return Column(
          children: List.generate(3, (_) => _buildSkeletonRow(theme)));
    }
    if (episodes == null || episodes.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Text(t.movie_detail.show.no_episodes,
            style: theme.textTheme.bodyMedium?.copyWith(color: theme.hintColor)),
      );
    }
    return Column(
      children: episodes
          .map((ep) => _buildEpisodeCard(context, theme, ep, seasonNumber,
              ValueKey('ep_${seasonNumber}_${ep['episode_number']}')))
          .toList(),
    );
  }

  Widget _buildSkeletonRow(ThemeData theme) {
    final block = BoxDecoration(
      color: theme.colorScheme.surfaceContainer,
      borderRadius: BorderRadius.circular(14),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          SizedBox(
            width: _stillWidth(context),
            child: AspectRatio(
                aspectRatio: 16 / 9, child: DecoratedBox(decoration: block)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FractionallySizedBox(
                  widthFactor: 0.8,
                  child: Container(height: 14, decoration: block),
                ),
                const SizedBox(height: 8),
                FractionallySizedBox(
                  widthFactor: 0.5,
                  child: Container(height: 10, decoration: block),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  double _stillWidth(BuildContext context) =>
      AppSizing.scale(context, 136).clamp(112.0, 180.0);

  Widget _buildEpisodeCard(BuildContext context, ThemeData theme,
      Map<String, dynamic> ep, int seasonNumber,
      [Key? key]) {
    final epNum = (ep['episode_number'] as num?)?.toInt() ?? 0;
    final title = ep['name'] as String? ?? '';
    final overview = ep['overview'] as String? ?? '';
    final stillPath = ep['still_path'] as String? ?? '';
    final runtime = (ep['runtime'] as num?)?.toInt();
    final rating = (ep['vote_average'] as num?)?.toDouble() ?? 0;
    final airDate = ep['air_date'] as String? ?? '';
    final meta = theme.textTheme.bodySmall?.copyWith(color: theme.hintColor);
    final side = Directionality.of(context) == TextDirection.rtl
        ? TextAlign.right
        : TextAlign.left;
    final placeholder = ColoredBox(
      color: theme.colorScheme.surfaceContainer,
      child: Center(child: Icon(Icons.tv_rounded, color: theme.hintColor)),
    );

    return Semantics(
      button: true,
      child: PressScale(
        child: GestureDetector(
          key: key,
          behavior: HitTestBehavior.opaque,
          onTap: () => context.push(
            '/show/${widget.showId}/season/$seasonNumber/episode/$epNum',
            extra: ep,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: _stillWidth(context),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: AspectRatio(
                      aspectRatio: 16 / 9,
                      child: stillPath.isNotEmpty
                          ? CachedNetworkImage(
                              imageUrl:
                                  'https://image.tmdb.org/t/p/w300$stillPath',
                              fit: BoxFit.cover,
                              placeholder: (_, __) => placeholder,
                              errorWidget: (_, __, ___) => placeholder,
                            )
                          : placeholder,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title.isEmpty ? '$epNum' : '$epNum. $title',
                          textDirection: directionOf(title),
                          textAlign: side,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleSmall
                              ?.copyWith(fontWeight: FontWeight.w700)),
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: 10,
                        runSpacing: 2,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          if (rating > 0)
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.star_rounded,
                                    size: 14, color: AppColors.ratingGold),
                                const SizedBox(width: 2),
                                Text(rating.toStringAsFixed(1),
                                    style: meta?.copyWith(
                                        color: theme.colorScheme.onSurface)),
                              ],
                            ),
                          if (airDate.isNotEmpty) Text(formatDate(context, airDate), style: meta),
                          if (runtime != null && runtime > 0)
                            Text(t.movie_detail.show.minutes(runtime), style: meta),
                        ],
                      ),
                      if (overview.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(overview,
                            textDirection: directionOf(overview),
                            textAlign: side,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: meta),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
