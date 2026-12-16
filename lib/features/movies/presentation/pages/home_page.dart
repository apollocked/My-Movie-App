import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_movie/core/di/injection.dart';
import 'package:my_movie/core/localization/translations.dart';
import 'package:my_movie/core/network/api_client.dart';
import 'package:my_movie/core/utils/locale_utils.dart';
import 'package:my_movie/core/utils/responsive.dart';
import 'package:my_movie/features/movies/presentation/blocs/settings_cubit/settings_cubit.dart';
import 'package:my_movie/features/movies/presentation/blocs/settings_cubit/settings_state.dart';
import 'package:my_movie/features/movies/presentation/blocs/movie_bloc/movie_bloc.dart';
import 'package:my_movie/features/movies/presentation/blocs/movie_bloc/movie_event.dart';
import 'package:my_movie/features/movies/presentation/blocs/movie_bloc/movie_state.dart';
import 'package:my_movie/features/shows/presentation/blocs/show_bloc/show_state.dart';
import 'package:my_movie/features/movies/presentation/widgets/watch_later_row.dart';
import 'package:my_movie/features/movies/presentation/widgets/home/content_toggle.dart';
import 'package:my_movie/features/movies/presentation/widgets/home/home_hero_section.dart';
import 'package:my_movie/features/movies/presentation/widgets/home/home_categories_section.dart';
import 'package:my_movie/features/shows/presentation/blocs/show_bloc/show_bloc.dart';
import 'package:my_movie/features/shows/presentation/blocs/show_bloc/show_event.dart';
import 'package:my_movie/features/shows/presentation/cubit/content_type_cubit.dart';
import 'package:my_movie/features/shows/presentation/widgets/home_hero_section.dart' as show_widgets;
import 'package:my_movie/features/shows/presentation/widgets/home_categories_section.dart' as show_widgets;

class MovieHomePage extends StatefulWidget {
  const MovieHomePage({super.key});

  @override
  State<MovieHomePage> createState() => _MovieHomePageState();
}

class _MovieHomePageState extends State<MovieHomePage> {
  final _scroll = ScrollController();
  // True once the hero has scrolled under the header.
  final _solidHeader = ValueNotifier(false);

  @override
  void initState() {
    super.initState();
    final locale = context.read<SettingsCubit>().state.locale;
    context.read<MovieBloc>().add(LoadMoviesByCategory('Trending',
        language: getTmdbLanguageCode(locale)));
    context.read<ShowBloc>().add(LoadShowsByCategory('Trending',
        language: getTmdbLanguageCode(locale)));
    _scroll.addListener(() {
      final threshold = AppSizing.hp(context, 72).clamp(460.0, 680.0) - 140;
      _solidHeader.value = _scroll.offset > threshold;
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    _solidHeader.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final movieBloc = context.read<MovieBloc>();
    final showBloc = context.read<ShowBloc>();
    final locale = context.select((SettingsCubit c) => c.state.locale);
    final contentType = context.watch<ContentTypeCubit>().state;
    final isMovies = contentType == ContentType.movies;
    final movieHero = context.select((MovieBloc b) =>
        b.state is MovieLoaded && (b.state as MovieLoaded).movies.isNotEmpty);
    final showHero = context.select((ShowBloc b) =>
        b.state is ShowLoaded && (b.state as ShowLoaded).shows.isNotEmpty);
    final heroShown = isMovies ? movieHero : showHero;
    final padding = MediaQuery.of(context).padding;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: BlocListener<SettingsCubit, SettingsState>(
        listenWhen: (previous, current) => previous.locale != current.locale,
        listener: (context, state) {
          final lang = getTmdbLanguageCode(state.locale);
          movieBloc.add(LoadMoviesByCategory('Trending', language: lang));
          context.read<ShowBloc>().add(LoadShowsByCategory('Trending', language: lang));
        },
        child: Stack(
          children: [
            RefreshIndicator(
              color: theme.colorScheme.onSurface,
              edgeOffset: padding.top + 56,
              onRefresh: () async {
                ApiClient.clearCache();
                final lang = getTmdbLanguageCode(locale);
                movieBloc.add(LoadMoviesByCategory('Trending', language: lang));
                showBloc.add(LoadShowsByCategory('Trending', language: lang));
              },
              child: CustomScrollView(
                controller: _scroll,
                physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics()),
                slivers: [
                  SliverToBoxAdapter(
                    child: isMovies
                        ? const HomeHeroSection()
                        : const show_widgets.ShowHomeHeroSection(),
                  ),
                  const SliverToBoxAdapter(child: SizedBox(height: 16)),
                  const SliverToBoxAdapter(child: WatchLaterRow()),
                  if (isMovies)
                    HomeCategoriesSection(apiClient: movieBloc.apiClient)
                  else
                    show_widgets.ShowHomeCategoriesSection(
                        apiClient: getIt<ApiClient>()),
                  SliverToBoxAdapter(
                      child: SizedBox(height: padding.bottom + 120)),
                ],
              ),
            ),
            Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: _buildHeader(theme, padding.top, heroShown)),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(ThemeData theme, double top, bool heroShown) {
    return ValueListenableBuilder<bool>(
      valueListenable: _solidHeader,
      builder: (context, scrolled, _) {
        final solid = scrolled || !heroShown;
        final fg = solid ? theme.colorScheme.onSurface : Colors.white;
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: solid && theme.brightness == Brightness.light
              ? SystemUiOverlayStyle.dark
              : SystemUiOverlayStyle.light,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: EdgeInsetsDirectional.fromSTEB(20, top + 8, 12, 8),
            decoration: BoxDecoration(
              color: solid
                  ? theme.scaffoldBackgroundColor
                  : Colors.transparent,
              border: Border(
                bottom: BorderSide(
                    color: solid ? theme.dividerColor : Colors.transparent,
                    width: 0.5),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    t.common.app_name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleLarge?.copyWith(
                        color: fg, fontWeight: FontWeight.w800),
                  ),
                ),
                ContentToggle(solid: solid),
              ],
            ),
          ),
        );
      },
    );
  }
}
